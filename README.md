# Şifre Saklama Uygulaması (Password Base) 🔐

Güvenli, yerel ve kullanıcı dostu şifre yönetim uygulaması. Bu uygulama, kullanıcıların parolalarını tek bir "Ana Şifre" (Master Password) ve biyometrik doğrulama ile cihazlarında güvenle saklamalarını sağlar. Tamamen yerel (çevrimdışı) çalışır ve hiçbir veriyi internete göndermez.

## 🚀 Özellikler

- **Güvenli Depolama:** Tüm şifreler, [Hive](https://pub.dev/packages/hive) veritabanı kullanılarak **AES-256** şifrelemesi ile cihazınızda yerel olarak saklanır.
- **Biyometrik Giriş (Parmak İzi / Yüz Tanıma):** Ana şifrenizi her seferinde girmek yerine cihazınızın biyometrik doğrulama sistemini (Touch ID / Face ID / Parmak izi) kullanabilirsiniz.
- **Tamamen Çevrimdışı (Offline):** Uygulama hiçbir veriyi buluta veya uzak bir sunucuya göndermez. Verileriniz sadece sizin cihazınızda kalır.
- **Dinamik Şifreleme Anahtarı:** Şifreleme anahtarları uygulama yüklendiğinde otomatik ve rastgele oluşturularak cihazın güvenli donanımsal alanında (Android Keystore / iOS Keychain) saklanır.
- **Modern ve Neon Tasarım:** Karanlık mod (Dark Mode) destekli, göz yormayan ve modern bir arayüze sahiptir.

## 📥 İndir ve Kur (APK)

Uygulamayı derlemekle uğraşmak istemiyorsanız, doğrudan telefonunuza indirip kurabilirsiniz:
1. Bu projedeki **[`apk/sifre_saklama_app.apk`](apk/sifre_saklama_app.apk)** dosyasına tıklayın.
2. Sağ üstteki veya ekrandaki **Download (İndir)** butonuna basarak dosyayı indirin.
3. Android telefonunuzda dosyayı açarak kurulumu tamamlayın (Bilinmeyen kaynaklardan yüklemeye izin vermeniz gerekebilir).

## 💻 Geliştiriciler İçin (Projeyi Çalıştırma)

Projeyi kendi bilgisayarınızda çalıştırmak veya geliştirmek isterseniz:

### Gereksinimler
- Flutter SDK (Sürüm 3.10.x veya üzeri önerilir)
- Dart SDK
- Android Studio / VS Code

### Kurulum Adımları
1. Repoyu klonlayın:
   ```bash
   git clone https://github.com/KULLANICI_ADINIZ/sifre_saklama_app.git
   ```
2. Proje dizinine gidin:
   ```bash
   cd sifre_saklama_app
   ```
3. Gerekli paketleri indirin:
   ```bash
   flutter pub get
   ```
4. Uygulamayı başlatın:
   ```bash
   flutter run
   ```

## 🔒 Güvenlik Hakkında Bilgi
Uygulama kodları açık kaynaktır ve güvenle incelenebilir. Hiçbir sabit anahtar (hardcoded secret) veya API key içermez.
Güvenlik katmanı: `Flutter Secure Storage` + `Hive AES Encryption` kombinasyonu ile sağlanmaktadır.

---
*Bu proje Flutter ile geliştirilmiştir.*
