# Shake2Calm 🧘‍♂️📱
Zeyneb BAYRAM
22080410005
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/dart-%230175C2.svg?style=for-the-badge&logo=dart&logoColor=white)
![Status](https://img.shields.io/badge/Status-LMS_Teslime_Hazır-success?style=for-the-badge)

**Shake2Calm**, anksiyete ve panik atak anlarında kullanıcıyı sakinleştirmek ve güvenliğini sağlamak için tasarlanmış bir mobil asistan uygulamasıdır. Kullanıcıların kriz anında karmaşık menülerle uğraşmasını engellemek için **hareket sensörleri (sallama)** ve **sesli rehberlik** teknolojilerini birleştirir.

## 🚀 Temel Özellikler
- **Sallama ile Tetikleme:** Telefonu salladığınız an nefes egzersizi ve konum paylaşımı otomatik başlar.
- **Sesli Asistan:** Egzersizler sırasında ve acil durumda size ve çevrenizdekilere sesli komutlar verir.
- **5-4-3-2-1 Topraklama:** Duyulara odaklanarak anksiyeteyi düşüren interaktif teknik.
- **Kalp Ritmi Simülasyonu:** Titreşimle kalp atışınızı yavaşlatmaya yardımcı olan haptik rehber.
- **SOS Fener:** Acil durumlarda Mors koduyla yardım sinyali.
- **Acil Durum Kartı:** Kriz anında konuşamıyorsanız telefonunuzun sizin yerinize durumu açıklamasını sağlar.

## 📊 Hafta İspat Tablosu
| Hafta | Konu | Yapılan Çalışma | İspat |
| :--- | :--- | :--- | :--- |
| **Hafta 1** | PRD & Planlama | Problem tanımı ve MVP planı. | [PRD.md](PRD.md) |
| **Hafta 2** | UI/UX & Layout | Modern Glassmorphism arayüz. | `lib/screens/home_screen.dart` |
| **Hafta 3** | State & Services | Servis tabanlı mimari ve state yönetimi. | `lib/services/shake_service.dart` |
| **Hafta 4** | Offline Storage | Yerel veri saklama (Hafta 8 zorunluluğu). | `lib/services/storage_service.dart` |
| **Hafta 5** | Device Sensors | Akselerometre entegrasyonu (Hafta 9 zorunluluğu). | `lib/services/shake_service.dart` |
| **Hafta 6** | Location (GPS) | Geolocator ile dinamik konum paylaşımı. | `lib/screens/home_screen.dart` |
| **Hafta 7** | Accessibility | Full TTS (Sesli Rehberlik) ve Semantics. | `lib/services/tts_service.dart` |
| **Hafta 8** | Advanced Hardware | Flashlight SOS ve Ritmik Haptik. | `lib/services/flashlight_service.dart` |

## 🛠 Kurulum ve Çalıştırma
1. Flutter SDK'nın yüklü olduğundan emin olun.
2. Repoyu klonlayın: `git clone https://github.com/zeynebyy/shake2calm`
3. Bağımlılıkları yükleyin: `flutter pub get`
4. Uygulamayı çalıştırın: `flutter run`

## 🎨 Tasarım Anlayışı
Uygulama, sakinleştirici bir etki yaratmak için **Teal ve Deniz tonları** üzerine kurulmuş, modern **Glassmorphism** estetiği ile tasarlanmıştır. Tüm etkileşimler erişilebilirlik (AA/AAA) standartlarına uygun geniş dokunma alanlarına sahiptir.

---
*Bu proje mental sağlık bilincini artırmak amacıyla geliştirilmiştir.*
