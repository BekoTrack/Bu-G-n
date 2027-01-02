# BUGÜN — mevcut mimariyi koruma notu

## 2027-01-02 yayın hazırlığı — güncel durum
- Tam özellikli yayın adayı `release/bugun-full-features-2027-01-02` dalında, PR #13 üzerinden hazırlanır. Uygulama kimliği `tr.bugun.app`, sürüm `0.1.9+10`, üretim flavor'ı `production`dır.
- Yeni ekranlar: kişisel takvim/notlar, kaydedilen yer notları senkronizasyonu, Ne Yenir?, topluluk etkinliği/davet/katılım, yönetici etkinlik takvimi, geri bildirim ve şehir fırsatları.
- Supabase yeni tabloları: `calendar_notes`, `saved_place_notes`, `community_event_responses`, `city_foods`, `city_food_suggestions`, `app_feedback`. Kişisel notlar kullanıcıya özel RLS ile korunur; admin yetkisi `auth.users.raw_app_meta_data.role = 'admin'` claim'inden okunur.
- `city_foods` tablosunda 81 il için 243 başlangıç kaydı bulunur. `where_to_eat` alanı yönetici tarafından gerçek bilgiyle doldurulur; başlangıç kayıtlarında doğrulanmamış işletme/venue uydurulmaz.
- `places` tablosu 81 ile tamamlandı. Ankara dışındaki yanlış Ankara kaynak atıfları temizlendi; OSM kimliği bulunan kayıtlar doğrudan OSM nesne bağlantısı taşır. `content_review_status != 'source_backed'` olan yer açıklamaları uygulamada gösterilmez. Yer adı/koordinat kayıtları korunur.
- Harita üzerinde OpenStreetMap atfı görünür olmalıdır. Harita karo istekleri ve kullanıcı notları gizlilik politikasında açıklanmıştır.
- `delete-account` Edge Function v8, takvim notları, kaydedilen yer notları, kullanıcı önerileri, etkinlikleri ve RSVP kayıtlarını da siler. Uygulama içi hesap silme bu fonksiyonu çağırır; web silme sayfası e-posta doğrulamalı akışı açar.
- `supabase/config.toml` canlı Edge Function JWT doğrulama ayarlarını korur. Kaynakları repoda olmayan canlı fonksiyonlar da izlenebilir hâle getirildi.
- Legacy `refresh-place-content` fonksiyonunu saatlik çağıran workflow kaldırıldı. `place-content-worker` güvenlik nedeniyle kapalıdır; yeniden açılmadan önce secret ve kaynak doğrulama akışı test edilmelidir.
- Etkinlik otomasyonunda şu an Ticketmaster Ankara senkronizasyonu aktiftir. Devlet Tiyatroları toplayıcısı kapalı kalmalıdır.
- Google Play'e yüklemeden önce Data Safety beyanı yeni hesap/profil, takvim, kaydedilen yerler, topluluk etkinlikleri/yanıtları ve kullanıcı geri bildirimi verilerini kapsayacak şekilde güncellenmelidir.
- Doğrulama iş akışı `.github/workflows/validate-restored-features.yml` tüm izlenen Edge Function'ları Deno ile denetler; Flutter analyze, test ve production APK derlemesi yapar.

## Değişiklik kuralı
- Çalışan ekranlar yeniden tasarlanmaz; yeni özellikler mevcut akışlara eklenir.
- Ana gezinme, renkler, logo, şehir seçimi, Bugün sekmesinin tarih filtresi ve mevcut öneri akışı korunur.
- Etkinlikler `public.events` + `EventService`; yerler `public.places` + `PlaceService`; şehir tercihi `CityPreferenceService` üzerinden okunur/yazılır.
- Yeni ekranlar doğrudan tabloya dağınık sorgular eklemek yerine mevcut servis/veri modelini izlemeli.
- Gerçek kaynak verisi yoksa uydurma kayıt gösterilmez; boş durum açıkça anlatılır.

## Şehir fırsatları
- Kullanıcılar Keşfet > Fırsatlar sekmesinden yayındaki fırsatları okuyabilir.
- Yeni fırsat ekleme/düzenleme/silme yalnızca Supabase Auth `app_metadata.role = 'admin'` yetkisiyle RLS tarafından kabul edilir. Ekrandaki gizleme yalnızca kullanıcı deneyimidir; asıl güvenlik veritabanı politikalarıdır.
- Yönetici yetkisi Supabase Auth `app_metadata.role = 'admin'` üzerinden verilir. Sahiplik devrinde eski işletici hesabının yönetici rolü kaldırılmalı, yeni işletici hesabına bu rol atanmalıdır. Değişiklikten sonra yeni JWT alınması için uygulamada oturum kapatılıp yeniden açılmalıdır. Bu dokümanda yönetici e-posta adresi tutulmaz.
- Fırsat tablosu: `public.offers`; güvenlik ve topluluk etkinliği tabloları: `supabase/migrations/011_city_offers_and_community_events.sql`.

## Birlikte etkinlik / davet
- Keşfet > Birlikte sekmesi `public.community_events` tablosunu kullanır.
- Oluşturulan davet kodu veritabanında saklanır, sonradan görüntülenip kopyalanabilir.
- Etkinlik oluşturmak için giriş gerekir. RLS, kullanıcının yalnızca kendi oluşturduğu etkinliği değiştirmesine izin verir.

## Veri kaynakları ve sınırlar
- Yer/etkinlik verileri Supabase'ten gelir; şehir filtresi mevcut şehir tercihine bağlıdır.
- Sinema katalog tabloları `cinema_venues`, `cinema_movies`, `cinema_screenings` olarak ayrıdır. Şu anda canlı veritabanında bu tablolarda sinema salonu/seans kaydı bulunmadığı için seanslar gösterilemez. Gerçek seanslar için lisanslı/resmî bir veri sağlayıcısı veya doğrulanmış veri aktarımı bağlanmalıdır; sahte seans üretilmemelidir.
- Güncel tam özellikli yayın doğrulaması `release/bugun-full-features-2027-01-02` dalındaki PR #13 ve `.github/workflows/validate-restored-features.yml` üzerinden yürütülür.


## 2026-10-22 bağlantı ve sinema kontrolü
- Flutter uygulamasındaki `AppConfig` varsayılan URL'si `https://yvshqvethzbwcgpqaptd.supabase.co`; kontrol edilen Supabase projesiyle eşleşiyor.
- Supabase'te `public.places` tablosunda 2.985 kayıt var ve sorgulanan şehirlerde `is_active=true` kayıtları mevcut (ör. Ankara 97, Adana 43). `public.events` tablosunda da aktif ve ileri tarihli etkinlikler mevcut (ör. Ankara 204, Adana 42). `places` ve `events` için anon/authenticated SELECT politikaları yalnızca aktif kayıtları okumaya izin veriyor. Bu, veritabanında veri bulunduğunu ve uygulama yapılandırmasının doğru projeye işaret ettiğini doğrular; gerçek Android cihazdaki ağ isteği ayrıca cihazda çalıştırılarak doğrulanmalıdır.
- Sinema tabloları canlı veritabanında boş: `cinema_venues=0`, `cinema_movies=0`, `cinema_screenings=0`. Dolayısıyla sinema ekranının boş olmasının doğrudan nedeni veri aktarımının/sağlayıcı bağlantısının henüz kurulmamasıdır; Supabase bağlantısı genel olarak yanlış projeye gitmiyor.
- Araştırmada TMDB, film kataloğu/görsel API'si sunuyor; ücretsiz kullanım ticari olmayan projeler ve atıf koşullarıyla sınırlı, ticari kullanım için lisans görüşmesi gerekiyor. TMDB film katalog API'si Türkiye'deki gerçek sinema seanslarının kaynağı değildir. Paribu Cineverse resmî sitesinde güncel seanslar yayınlanıyor ancak kamuya açık, lisanslı bir seans API'si doğrulanamadı. Uygulamaya resmî Paribu Cineverse sitesine yönlendirme eklendi; izinsiz site API'si kazınmıyor. Uygulama içinde otomatik seans göstermek için sağlayıcıdan yazılı veri/API izni ve kimlik bilgileri gerekir.


## TMDB entegrasyonu ve zorunlu bilgilendirme (2026-10-22)
- Supabase Edge Function `tmdb-cinema` canlı projeye dağıtıldı. API Read Access Token istemciye gömülmez; `TMDB_API_READ_ACCESS_TOKEN` adıyla Supabase Edge Function Secret olarak ayarlanmalıdır. Secret ayarlanana kadar fonksiyon `TMDB_NOT_CONFIGURED` / HTTP 503 döndürür.
- Fonksiyon TMDB v3 `/movie/now_playing` uç noktasını `language=tr-TR`, `region=TR` parametreleriyle çağırır; sayfa parametresi 1-5 aralığında sınırlandırılır ve API token sunucu tarafında kalır.
- Flutter Sinema ekranı TMDB kataloğundan Türkiye'de vizyondaki film başlığı, vizyon tarihi, özet ve afişleri göstermeyi dener. Bu, şehir bazlı sinema salonu veya gerçek seans saati verisi değildir; bu ayrım kullanıcıya açıkça belirtilir.
- Profil > Hakkında ve veri kaynakları bölümüne TMDB atıf metni ve resmi atıf koşulları bağlantısı eklendi. Sinema ekranında da bildirim gösterilir. TMDB'nin resmi koşulları ayrıca onaylı TMDB logosunun uygulamada kullanılmasını ve şu metnin görünür olmasını ister: `This product uses the TMDB API but is not endorsed or certified by TMDB.` Logo varlığı henüz repoya eklenmediği için logo şartı tamamlanmış sayılmaz; TMDB'nin resmi logo/atıf sayfasından uygun varlık alınarak uygulamanın Hakkında bölümüne eklenmelidir.
- TMDB geliştirici API'si ücretsiz ancak yalnızca ticari olmayan kullanım ve kaynak atfı koşullarıyla sunulur. Uygulamanın temel amacı gelir elde etmekse ticari lisans için TMDB ile iletişime geçilmelidir. Kaynak: https://developer.themoviedb.org/docs/faq
- TMDB, Türkiye'deki gerçek sinema seans saatlerinin kaynağı değildir. Gerçek seans entegrasyonu için sinema işletmecisi/dağıtıcıdan ayrı ve uygun lisanslı bir kaynak gerekir.
- API limitlerinde HTTP 429 yanıtına uyulmalı; TMDB dokümanındaki yaklaşık 40 istek/saniye üst sınırı değişebilir, gereksiz toplu istek yapılmamalıdır. Kaynak: https://developer.themoviedb.org/docs/rate-limiting
- Kurulum: Supabase Dashboard > Edge Functions > Secrets > Add new secret; name `TMDB_API_READ_ACCESS_TOKEN`, value TMDB hesabındaki API Settings > API Read Access Token. Bu değer uygulama koduna, GitHub'a veya istemciye eklenmemelidir.
