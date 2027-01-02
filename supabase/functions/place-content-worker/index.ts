import "jsr:@supabase/functions-js/edge-runtime.d.ts";
import { createClient } from "npm:@supabase/supabase-js@2";

const cors = {"Access-Control-Allow-Origin":"*","Access-Control-Allow-Headers":"content-type, x-place-worker-secret","Access-Control-Allow-Methods":"POST, OPTIONS"};
const out = (data: unknown, status=200) => new Response(JSON.stringify(data), {status,headers:{...cors,"Content-Type":"application/json"}});
const norm = (s:string) => s.toLocaleLowerCase("tr-TR").normalize("NFD").replace(/[\u0300-\u036f]/g,"").replace(/ı/g,"i").replace(/[^a-z0-9 ]/g," ").replace(/\s+/g," ").trim();

function textOf(html:string):string {
  const clean = html.replace(/<!--[\s\S]*?-->/g," ")
    .replace(/<script\b[^>]*>[\s\S]*?<\/script>/gi," ")
    .replace(/<style\b[^>]*>[\s\S]*?<\/style>/gi," ")
    .replace(/<nav\b[^>]*>[\s\S]*?<\/nav>/gi," ")
    .replace(/<footer\b[^>]*>[\s\S]*?<\/footer>/gi," ")
    .replace(/<header\b[^>]*>[\s\S]*?<\/header>/gi," ");
  return clean.replace(/<(br|\/p|\/div|\/li|\/h[1-6]|\/section|\/tr)\s*>/gi,"\n")
    .replace(/<[^>]+>/g," ").replace(/&nbsp;|&#160;/gi," ")
    .replace(/&amp;/gi,"&").replace(/&quot;/gi,'"').replace(/&#39;/gi,"'")
    .replace(/[ \t]+/g," ").replace(/\s*\n\s*/g,"\n").replace(/\n{2,}/g,"\n")
    .trim().slice(0,10000);
}
function safeUrl(raw:string):URL|null {
  try {
    const u=new URL(raw), h=u.hostname.toLowerCase();
    if(u.protocol!=="https:" || !h.includes(".") || h==="localhost" || h==="127.0.0.1" || h.startsWith("10.") || h.startsWith("192.168.") || /^172\.(1[6-9]|2\d|3[01])\./.test(h) || h==="169.254.169.254") return null;
    return u;
  } catch { return null; }
}
function rootDomain(host:string):string {
  const p=host.toLowerCase().split(".");
  return p.length>=3 && p[p.length-1]==="tr" ? p.slice(-3).join(".") : p.slice(-2).join(".");
}
function sourceClass(host:string):string {
  const h=host.toLowerCase();
  return h.endsWith(".gov.tr") || h.endsWith(".bel.tr") || h.endsWith(".edu.tr") || h.endsWith(".unesco.org") || h==="unesco.org" ? "official_or_institutional" : h.endsWith(".org") ? "nonprofit_or_cultural" : "other";
}
function parseJson(s:string):any {
  const t=s.trim(), a=t.indexOf("{"), b=t.lastIndexOf("}");
  if(a<0 || b<=a) throw new Error("model_json_missing");
  return JSON.parse(t.slice(a,b+1));
}
async function callGemini(key:string,payload:any):Promise<any> {
  const r=await fetch("https://generativelanguage.googleapis.com/v1beta/models/gemini-3.5-flash-lite:generateContent",{
    method:"POST",headers:{"Content-Type":"application/json","x-goog-api-key":key},
    body:JSON.stringify(payload),signal:AbortSignal.timeout(45000)
  });
  if(!r.ok) { const detail=await r.text(); throw new Error("gemini_http_"+r.status+":"+detail.slice(0,500)); }
  return await r.json();
}

Deno.serve(async(req:Request)=>{
  if(req.method==="OPTIONS") return new Response("ok",{headers:cors});
  if(req.method!=="POST") return out({error:"POST required"},405);
  const url=Deno.env.get("SUPABASE_URL"), service=Deno.env.get("SUPABASE_SERVICE_ROLE_KEY"), key=Deno.env.get("GEMINI_API_KEY");
  if(!url || !service || !key) return out({error:"Worker secrets missing"},503);
  const db=createClient(url,service,{auth:{persistSession:false,autoRefreshToken:false}});
  let body:any={}; try{body=await req.json();}catch{}
  const cfg=await db.from("place_content_worker_config").select("worker_token,active").eq("id",1).maybeSingle();
  if(cfg.error || !cfg.data || req.headers.get("x-place-worker-secret")!==cfg.data.worker_token) return out({error:"Unauthorized"},401);
  if(!cfg.data.active && body.test!==true) return out({error:"Worker paused"},423);
  const limit=Math.max(1,Math.min(2,Number.isInteger(body.limit)?body.limit:1));
  let q=db.from("place_content_jobs").select("id,place_id,attempt_count").eq("status","pending").lte("next_attempt_at",new Date().toISOString()).order("priority").order("created_at").limit(limit);
  if(typeof body.place_id==="string" && body.place_id.trim()) q=q.eq("place_id",body.place_id.trim());
  const selected=await q;
  if(selected.error) return out({error:"Queue read failed"},500);
  const outcomes:any[]=[];

  for(const job of selected.data||[]){
    const claimed=await db.from("place_content_jobs").update({status:"researching",last_attempt_at:new Date().toISOString(),attempt_count:job.attempt_count+1,updated_at:new Date().toISOString()}).eq("id",job.id).eq("status","pending").select("id").maybeSingle();
    if(claimed.error || !claimed.data){outcomes.push({place_id:job.place_id,status:"claim_skipped"});continue;}
    try{
      const got=await db.from("places").select("id,name,city,category,place_type,address,latitude,longitude,is_active").eq("id",job.place_id).maybeSingle();
      if(got.error || !got.data) throw new Error("place_unavailable");
      const p=got.data;
      const prompt="Türkiye'de şehir rehberi için bu yeri Google Search ile araştır: "+JSON.stringify({name:p.name,city:p.city,category:p.category,type:p.place_type,address:p.address,coordinates:[p.latitude,p.longitude]})+". En az 3 bağımsız kaynak bul; öncelik bakanlık, il kültür müdürlüğü, belediye, valilik, müze, üniversite, UNESCO ve güvenilir kültür kurumları. Aynı kurumun alt sayfaları bağımsız sayılmaz. Yer tam olarak bu şehirde mi, halka açık ve ziyaret edilmeye değer mi? Klinik, sıradan işletme, askerî tesis, konut, bağlamsız heykel/büst veya turistik niteliği belirsiz POI ise bunu belirt. Açıklama uydurma; yalnızca kaynak araştırması yap.";
      const search=await callGemini(key,{contents:[{role:"user",parts:[{text:prompt}]}],tools:[{google_search:{}}],generationConfig:{temperature:0.1}});
      const cand=search.candidates && search.candidates[0];
      const chunks=cand && cand.groundingMetadata && cand.groundingMetadata.groundingChunks || [];
      const found:any[]=[]; const seen=new Set<string>();
      for(const ch of chunks){
        const raw=ch.web && ch.web.uri; if(typeof raw!=="string") continue;
        const u=safeUrl(raw); if(!u || seen.has(u.toString())) continue;
        seen.add(u.toString()); found.push({url:u.toString(),title:String(ch.web.title||u.hostname)});
      }
      const fetched:any[]=[];
      for(const item of found.slice(0,7)){
        try{
          const res=await fetch(item.url,{headers:{"User-Agent":"BUGUN-PlaceResearch/1.0"},redirect:"follow",signal:AbortSignal.timeout(12000)});
          const final=safeUrl(res.url); if(!res.ok || !final) continue;
          const ct=res.headers.get("content-type")||""; if(!ct.includes("text/html") && !ct.includes("text/plain")) continue;
          const html=await res.text(), txt=ct.includes("text/html")?textOf(html):html.trim().slice(0,10000);
          const titleMatch=html.match(/<title[^>]*>([\s\S]*?)<\/title>/i);
          const title=(titleMatch?titleMatch[1].replace(/<[^>]+>/g," "):item.title).trim().slice(0,250);
          const host=final.hostname.toLowerCase(), both=norm(title+" "+txt);
          const nm=both.includes(norm(p.name)), cm=both.includes(norm(p.city));
          fetched.push({source_url:final.toString(),source_title:title,domain:host,registrable_domain:rootDomain(host),source_class:sourceClass(host),fetched_text:txt,name_match:nm,city_match:cm,supports_place:nm&&cm&&txt.length>=250,relevance_reason:nm&&cm?"Yer ve şehir adı kaynak metninde bulundu":"Yer veya şehir adı kaynak metninde bulunamadı",metadata:{search_title:item.title,http_status:res.status,content_type:ct}});
        }catch{}
      }
      if(fetched.length){
        const rows=fetched.map(s=>({job_id:job.id,place_id:p.id,...s}));
        const saved=await db.from("place_content_sources").upsert(rows,{onConflict:"job_id,source_url"});
        if(saved.error) throw new Error("source_save_failed");
      }
      const valid=fetched.filter(s=>s.supports_place);
      const domains=new Set(valid.map(s=>s.registrable_domain));
      const official=valid.filter(s=>s.source_class==="official_or_institutional").length;
      if(valid.length<2 || domains.size<2 || official<1){
        const reason="En az iki bağımsız alan adı ve bir resmî/kurumsal kaynakla doğrulama yapılamadı.";
        await db.from("place_content_jobs").update({status:"needs_review",last_error:reason,updated_at:new Date().toISOString()}).eq("id",job.id);
        await db.from("place_content_audit").insert({place_id:p.id,job_id:job.id,action:"source_threshold_not_met",metadata:{found:found.length,fetched:fetched.length,valid_sources:valid.length,independent_domains:domains.size,official_sources:official}});
        outcomes.push({place_id:p.id,status:"needs_review",sources:valid.length,independent_domains:domains.size,official_sources:official}); continue;
      }
      const bundle=valid.slice(0,5).map((s,i)=>({source_index:i,title:s.source_title,url:s.source_url,domain:s.registrable_domain,source_class:s.source_class,text:s.fetched_text.slice(0,4000)}));
      const draftPrompt="Türkçe şehir rehberi editörüsün. Yalnızca kaynaklarda açıkça bulunan bilgileri kullan. Bu kayıt gerçekten belirtilen şehirdeki, halka açık ve ziyaret edilmeye değer bir yer mi? Sıradan işletme, klinik, askerî tesis, konut, bağlamsız heykel/büst veya ilgisiz POI ise eligible=false. Olgusal her iddia için en az iki farklı source_index belirt. JSON dışında hiçbir şey döndürme: {eligible:boolean,reason:string,short_description:string,long_description:string,facts:[{claim:string,supported_by:number[]}],quality_score:number}. Kısa açıklama 40-300, uzun açıklama 150-1500 karakter olsun. Ulaşım, ücret, saat veya tarih uydurma. KAYIT "+JSON.stringify({name:p.name,city:p.city,category:p.category,type:p.place_type,address:p.address})+" KAYNAKLAR "+JSON.stringify(bundle);
      const draftResponse=await callGemini(key,{contents:[{role:"user",parts:[{text:draftPrompt}]}],generationConfig:{temperature:0.1,responseMimeType:"application/json"}});
      const draftText=draftResponse.candidates && draftResponse.candidates[0] && draftResponse.candidates[0].content && draftResponse.candidates[0].content.parts.map((x:any)=>x.text||"").join("\n");
      const draft=parseJson(draftText||"");
      const facts=Array.isArray(draft.facts)?draft.facts:[];
      const factsOk=facts.length>=2 && facts.every((f:any)=>typeof f.claim==="string" && f.claim.trim().length>10 && Array.isArray(f.supported_by) && f.supported_by.length>=2 && f.supported_by.every((n:any)=>Number.isInteger(n)&&n>=0&&n<bundle.length));
      if(draft.eligible!==true || !factsOk || typeof draft.short_description!=="string" || draft.short_description.trim().length<40 || draft.short_description.trim().length>300 || typeof draft.long_description!=="string" || draft.long_description.trim().length<150 || draft.long_description.trim().length>1500){
        const reason=String(draft.reason||"İçerik kalite kontrolü geçemedi.").slice(0,800);
        await db.from("place_content_jobs").update({status:"needs_review",last_error:reason,updated_at:new Date().toISOString()}).eq("id",job.id);
        await db.from("place_content_audit").insert({place_id:p.id,job_id:job.id,action:"draft_rejected_by_validation",metadata:{reason,facts_valid:factsOk,source_count:valid.length}});
        outcomes.push({place_id:p.id,status:"needs_review",reason}); continue;
      }
      const auditPrompt="Bağımsız doğruluk denetçisi olarak taslağı kaynaklarla cümle cümle karşılaştır. Desteklenmeyen tek bir olgusal ifade, şehir/yer karışıklığı veya uydurma ayrıntı varsa approved=false. JSON döndür: {approved:boolean,unsupported_claims:string[],reason:string}. "+JSON.stringify({short_description:draft.short_description,long_description:draft.long_description,facts,sources:bundle});
      const auditResponse=await callGemini(key,{contents:[{role:"user",parts:[{text:auditPrompt}]}],generationConfig:{temperature:0,responseMimeType:"application/json"}});
      const auditText=auditResponse.candidates && auditResponse.candidates[0] && auditResponse.candidates[0].content && auditResponse.candidates[0].content.parts.map((x:any)=>x.text||"").join("\n");
      const audit=parseJson(auditText||"");
      const reason=audit.approved===true && (!Array.isArray(audit.unsupported_claims)||audit.unsupported_claims.length===0)?"İki aşamalı AI kontrolü geçti; yayın öncesi yönetici incelemesi bekliyor.":String(audit.reason||"İkinci doğrulama aşaması onaylamadı.").slice(0,800);
      const inserted=await db.from("place_content_drafts").insert({job_id:job.id,place_id:p.id,short_description:draft.short_description.trim(),long_description:draft.long_description.trim(),fact_claims:facts,quality_score:Number.isFinite(Number(draft.quality_score))?Math.max(0,Math.min(100,Number(draft.quality_score))):null,source_count:valid.length,official_source_count:official,model_name:"gemini-3.5-flash-lite",status:"needs_review",decision_reason:reason}).select("id").single();
      if(inserted.error || !inserted.data) throw new Error("draft_save_failed");
      await db.from("place_content_jobs").update({status:"draft_ready",last_error:null,updated_at:new Date().toISOString()}).eq("id",job.id);
      await db.from("place_content_audit").insert({place_id:p.id,job_id:job.id,action:"draft_created",after_data:{draft_id:inserted.data.id,short_description:draft.short_description,long_description:draft.long_description},metadata:{source_count:valid.length,independent_domains:domains.size,official_sources:official,second_pass_approved:audit.approved===true,unsupported_claims:audit.unsupported_claims||[],auto_publish:false}});
      outcomes.push({place_id:p.id,status:"draft_ready",draft_id:inserted.data.id,sources:valid.length,independent_domains:domains.size,official_sources:official,second_pass_approved:audit.approved===true});
    }catch(e){
      const msg=e instanceof Error?e.message:"unknown_error", tries=job.attempt_count+1;
      await db.from("place_content_jobs").update({status:tries>=3?"needs_review":"pending",last_error:msg.slice(0,800),next_attempt_at:new Date(Date.now()+(tries>=3?24:6)*3600000).toISOString(),updated_at:new Date().toISOString()}).eq("id",job.id);
      outcomes.push({place_id:job.place_id,status:tries>=3?"needs_review":"pending",error:msg});
    }
  }
  return out({processed:outcomes.length,outcomes,mode:"staging_only",public_places_updated:0});
});