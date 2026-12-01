# Tam yedekleme — kurulum planı
Mevcut admin JSON dışa aktarımı kısmi yedektir; tam yedek olarak kabul edilmez.
## Sunucu tarafı
- Ayrı, yetkili yedekleme işçisi; yönetici oturumu sunucuda doğrulanır. Servis anahtarı tarayıcıya veya GitHub deposuna konmaz.
- PostgreSQL mantıksal yedeği: şema, veriler, RLS, fonksiyonlar ve desteklenen Auth kayıtları. Supabase yönetilen şemalarının geri yükleme sınırlamaları ayrıca doğrulanır.
- Storage: tüm gerekli bucket nesneleri sayfalı listeleme ile indirilir; özel dergi dosyaları dahil. Nesne yolu, boyutu ve SHA-256 manifesti kaydedilir.
- Git kaynak sürümü ve commit kimliği, dağıtım ayarları ve gizli değerlerin kendisi hariç yapılandırma envanteri.
- Şifreli arşiv, Supabase dışında ayrı erişim kontrollü depolama. Anahtar ayrı tutulur. Başarısız veya eksik arşiv başarılı olarak işaretlenmez.
- Günlük zamanlama, 30 günlük saklama hedefi; silme ancak doğrulanmış yeni yedek ve saklama politikası sonrası.
## Yönetim paneli
Tam yedek isteği, iş kimliği, ilerleme, doğrulama sonucu ve kısa süreli yetkili indirme. Geri yükleme ayrı onay ve test ortamı gerektirir.
## Kabul testi
1. Ayrı test projesine geri yükle; üretime yazma.
2. Tablo satır sayıları, nesne sayıları ve SHA-256 değerlerini karşılaştır.
3. Ürün galerileri, varyantlar, RLS, yönetici ve normal üye erişimini test et.
4. Ücretli abonelik kurulduğunda ödeme olayları ve erişim haklarını test et; gerçek ödeme tetikleme.
5. Kurtarma süresi ve veri kaybı aralığını kaydet.
## Kurulum ön koşulları
Yetkili sunucu çalıştırma ortamı, güvenli secret deposu, veritabanı bağlantısı, Storage okuma yetkisi, bağımsız yedek hedefi ve şifreleme anahtarı. Bunlar sağlanmadan tam yedekleme düğmesi etkinleştirilmez.
