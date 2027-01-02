-- Add the missing Bayburt coverage using government cultural-inventory sources.
-- Coordinates: official inventory for the castle and underground city; OpenStreetMap for Baksı Museum.
insert into public.places
(name,category,place_type,city,address,latitude,longitude,slug,short_description,long_description,source_url,external_source,verified,trust_score,is_active,content_review_status,verified_at,content_updated_at,tags)
select v.name,v.category,v.place_type,v.city,v.address,v.latitude,v.longitude,v.slug,v.short_description,v.long_description,v.source_url,v.external_source,true,95,true,'source_backed',now(),now(),v.tags::jsonb
from (values
(
 'Bayburt Kalesi','Tarih','Kale','Bayburt','Kaleardı Mahallesi, Bayburt Merkez, Bayburt',
 40.2583,40.2342,'bayburt-kalesi',
 'Bayburt’un kuzeyindeki kayalık yükseltide yer alan, çift sıra surları ve tarihî taş işçiliğiyle öne çıkan kale.',
 'Bayburt Kalesi, kentin kuzeyinde Çoruh vadisine hâkim kayalık bir yükselti üzerinde bulunur. İç ve dış sur hatları ile taş işçiliği, yapının farklı dönemlerde savunma amacıyla kullanıldığını gösterir. Doğu Karadeniz Kültür Envanteri ilk kuruluşunu Roma dönemine tarihler; kale sonraki dönemlerde de kullanılmış ve onarılmıştır. Kaynak, alanda ayrıntılı bilimsel kazı verisinin sınırlı olduğunu özellikle belirtir.',
 'https://www.karadeniz.gov.tr/bayburt-kalesi/','Doğu Karadeniz Kültür Envanteri',
 '["tarih","kale","mimari","kültürel miras"]'
),
(
 'Aydıntepe Yeraltı Şehri','Tarih','Yeraltı şehri','Bayburt','Aydıntepe İlçe Merkezi, Aydıntepe, Bayburt',
 40.3885,40.1509,'aydintepe-yeralti-sehri',
 'Aydıntepe ilçe merkezinin altında, tüf kayaya oyulmuş galeriler ve tonozlu odalardan oluşan yeraltı yerleşimi.',
 'Aydıntepe Yeraltı Şehri, ilçe merkezinin altında yüzeyden yaklaşık 2–2,5 metre derinde uzanır. Ana kayaya oyulmuş galeriler, tonozlu odalar ve bu odaları birbirine bağlayan geçitlerden oluşur; yapımında dışarıdan yapı malzemesi kullanılmamıştır. Yapının kesin yapım ve kullanım dönemi kaynaklarda kesinleştirilmediğinden, dönemine ilişkin farklı görüşler bulunduğu not edilmelidir.',
 'https://www.karadeniz.gov.tr/aydintepe-yer-alti-sehri-2/','Doğu Karadeniz Kültür Envanteri',
 '["arkeoloji","yeraltı şehri","tarih","kültürel miras"]'
),
(
 'Baksı Müzesi','Kültür','Müze','Bayburt','Bayraktar Köyü, Çayırlar Mevkii, Bayburt',
 40.38572,40.56627,'baksi-muzesi',
 'Bayraktar köyünde, çağdaş sanat ile geleneksel el sanatlarını bir araya getiren müze.',
 'Baksı Müzesi, Bayburt merkezine yaklaşık 35 kilometre uzaklıktaki Bayraktar köyünde yer alır. 2010 yılında açılan müze, çağdaş sanat eserleri ile yerel ve geleneksel el sanatlarını aynı kültür alanında buluşturur. Sergi alanlarının yanında atölye, kütüphane ve etkinlik mekânları da bulunur. Konum koordinatları OpenStreetMap kaydından alınmıştır.',
 'https://www.karadeniz.gov.tr/baksi-muzesi/','Doğu Karadeniz Kültür Envanteri; OpenStreetMap',
 '["müze","sanat","kültür","el sanatları"]'
)
) as v(name,category,place_type,city,address,latitude,longitude,slug,short_description,long_description,source_url,external_source,tags)
where not exists (
 select 1 from public.places p
 where lower(trim(p.city))=lower(trim(v.city))
 and (lower(trim(p.name))=lower(trim(v.name)) or p.slug=v.slug)
);
