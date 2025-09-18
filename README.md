# Komşu Yardımlaşması - Neighborhood Cooperation App

Komşu Yardımlaşması, komşuların birbirine yardım edebildiği, yardım ilanları paylaşabildiği ve mesajlaşabildiği bir mobil uygulamadır.

## 🚀 Özellikler

### Ana Sayfa
- Yardım ilanlarını görüntüleme
- Kategoriye göre filtreleme (Eşya, Ders, Yol Yardımı, Paket, Diğer)
- Yardım etme ve puan kazanma
- Yeni ilan oluşturma
- Gerçek zamanlı güncelleme

### Mesajlaşma
- Yardım edenllerle özel mesajlaşma
- Okunmamış mesaj bildirimleri
- Anlık sohbet deneyimi
- Mesaj geçmişi

### Profil
- Kullanıcı bilgileri ve istatistikleri
- Oluşturulan yardım ilanları
- Yardım geçmişi
- Puan sistemi ve değerlendirmeler

## 🛠 Teknoloji Stack'i

- **Frontend**: Flutter (Dart)
- **State Management**: Provider
- **UI Components**: Material Design 3
- **HTTP Requests**: http package
- **Image Caching**: cached_network_image
- **Internationalization**: intl

## 📱 Sayfa Yapısı

### Bottom Navigation
1. **Ana Sayfa**: Yardım ilanlarını görüntüleme ve filtreleme
2. **Mesajlar**: Sohbet listesi ve özel mesajlaşma
3. **Profil**: Kullanıcı profili ve ayarlar

## 🏗 Proje Yapısı

```
lib/
├── main.dart                 # Ana uygulama giriş noktası
├── models/                   # Veri modelleri
│   ├── user.dart
│   ├── help_request.dart
│   ├── message.dart
│   └── models.dart
├── providers/                # State management
│   ├── user_provider.dart
│   ├── help_request_provider.dart
│   ├── message_provider.dart
│   └── providers.dart
├── pages/                    # Ana sayfalar
│   ├── home_page.dart
│   ├── messages_page.dart
│   ├── profile_page.dart
│   └── pages.dart
├── widgets/                  # Yeniden kullanılabilir bileşenler
│   ├── help_request_card.dart
│   ├── category_filter_chips.dart
│   ├── conversation_tile.dart
│   ├── message_bubble.dart
│   ├── loading_widget.dart
│   └── widgets.dart
├── navigation/               # Navigasyon ve routing
│   ├── main_navigation.dart
│   ├── auth_page.dart
│   └── navigation.dart
└── theme/                    # UI tema ve renkler
    └── app_theme.dart
```

## 🎨 Tasarım Sistemi

### Renkler
- **Primary**: Yeşil (#4CAF50) - Yardımlaşma ve güven
- **Secondary**: Turuncu (#FF9800) - Enerji ve sıcaklık
- **Kategori Renkleri**: Her kategori için özel renkler
- **Status Renkleri**: Başarı, hata, uyarı, bilgi

### Tipografi
- Material Design 3 text styles
- Okunabilirlik odaklı font boyutları
- Hiyerarşik metin yapısı

## 🚀 Başlangıç

### Gereksinimler
- Flutter SDK (3.0+)
- Dart SDK
- Android Studio / VS Code
- Android/iOS emulator veya fiziksel cihaz

### Kurulum

1. Proje klasörüne gidin:
```bash
cd cooperateneighbourhood
```

2. Bağımlılıkları yükleyin:
```bash
flutter pub get
```

3. Uygulamayı çalıştırın:
```bash
flutter run
```

### Build Komutları

```bash
# Android APK
flutter build apk

# Android App Bundle
flutter build appbundle

# iOS
flutter build ios

# Web
flutter build web

# Windows
flutter build windows
```

## 🧪 Test

```bash
# Unit testler
flutter test

# Widget testler
flutter test test/widget_test.dart

# Analiz
flutter analyze
```

## 📝 Kullanım

### Giriş Yapma
1. Telefon numaranızı girin
2. "Giriş Yap" butonuna tıklayın
3. Otomatik olarak ana sayfaya yönlendirileceksiniz

### Yardım İlanı Oluşturma
1. Ana sayfada "+" butonuna tıklayın
2. İlan bilgilerini doldurun
3. Kategori seçin
4. "İlan Yayınla" butonuna tıklayın

### Yardım Etme
1. Ana sayfada bir ilana tıklayın
2. "Yardım Et" butonuna tıklayın
3. Puan kazanın ve mesajlaşmaya başlayın

### Mesajlaşma
1. Mesajlar sekmesine gidin
2. Bir sohbete tıklayın
3. Mesaj yazın ve gönderin

## 🤝 Katkıda Bulunma

1. Fork edin
2. Feature branch oluşturun (`git checkout -b feature/amazing-feature`)
3. Commit yapın (`git commit -m 'Add some amazing feature'`)
4. Push edin (`git push origin feature/amazing-feature`)
5. Pull Request açın

## 📄 Lisans

Bu proje MIT lisansı altında lisanslanmıştır.

## 📞 İletişim

Sorularınız için lütfen iletişime geçin.

---

**Not**: Bu uygulama demo amaçlı olup, gerçek bir backend servisi kullanmamaktadır. Tüm veriler mock data olarak sağlanmıştır.
