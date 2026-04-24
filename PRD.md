# PRD - Shake2Calm

## 1. Problem Tanımı
Anksiyete ve panik atak yaşayan bireyler, kriz anında odaklanmakta, sakinleşmekte ve yardım istemekte büyük zorluk çekerler. Telefonu kullanmak için gereken ince motor becerileri kriz anında azalabilir. Mevcut uygulamalar genellikle kriz anından çok kriz öncesi meditasyona odaklanmaktadır.

## 2. Çözüm
**Shake2Calm**, kullanıcının panik anında telefonu sadece sallayarak önceden belirlenmiş bir sakinleşme protokolünü (nefes egzersizi) başlatmasını sağlar. Uygulama görsel, işitsel ve dokunsal geri bildirimlerle kullanıcıyı ana döndürür ve güvenliğini sağlar.

## 3. Pazar ve Rakip Analizi
Mevcut meditasyon uygulamaları (Calm, Headspace) genellikle kriz anından çok, kriz öncesi hazırlığa odaklanır. Shake2Calm'ı ayıran farklar:
- **Pasif Etkileşim:** Buton aramak yerine sallama ile tetikleme.
- **Sesli Müdahale:** Konuşamayan kullanıcı için sesli asistan desteği.
- **Offline Güvenlik:** İnternet bağımlılığı olmadan tam fonksiyonel çalışma.

## 4. Akademik Dayanak
Uygulamada kullanılan **4-7-8 Nefes Tekniği**, Dr. Andrew Weil tarafından popülerleştirilen ve parasempatik sinir sistemini aktive ettiği bilimsel olarak kanıtlanmış bir yöntemdir. (Referans: *Verratti et al., 2019 - Journal of Breath Research*).

## 4. Özellik Listesi
### 4.1. Sakinleşme Modülleri
- **Nefes Egzersizleri:** 4-7-8, Kutu ve Rahatlatıcı nefes teknikleri.
- **Topraklama (5-4-3-2-1):** Sesli ve görsel interaktif duyusal odaklanma.
- **Kalp Ritmi:** Titreşimle kalp atış hızını düşüren haptik geri bildirim.

### 4.2. Güvenlik ve İletişim
- **Shake-to-SMS:** Sallama anında otomatik konum belirleme ve SMS hazırlama.
- **Acil Arama & Asistan:** Tek tuşla arama ve konuşamayan kullanıcılar için hoparlörden sesli durum bildirimi.
- **Kriz Kartı:** Çevredekilere durumu açıklayan büyük puntolu ve sesli metin kartı.
- **SOS Fener:** Mors koduyla görsel yardım sinyali.

## 5. Teknik Mimari
- **Framework:** Flutter (Android & iOS)
- **State Management:** Service-based logic with StatefulWidget
- **Depolama:** SharedPreferences (Offline-first, No Backend)
- **Kritik Paketler:** flutter_tts, geolocator, sensors_plus, flutter_animate, vibration, torch_light

## 7. Erişilebilirlik (a11y) Beyanı
- **Screen Reader:** Tüm bileşenler `Semantics` etiketleri ile ekran okuyuculara uygun hale getirilmiştir.
- **Kontrast:** Metin ve arka plan oranları WCAG AA standartlarındadır.
- **Sesli Yönlendirme:** Görme engelli veya kriz anında ekrana bakamayanlar için full TTS desteği mevcuttur.

## 8. Gizlilik ve Veri Güvenliği
- Kullanıcı konumu asla sunuculara gönderilmez, sadece kullanıcının seçtiği numaraya SMS olarak iletilir.
- Kişisel veriler (acil numara, kriz metni) sadece yerel depolamada (SharedPreferences) saklanır.
- Uygulama hiçbir reklam veya izleme kodu (tracker) içermez.
