# YanYana — Etkinlik arkadaşı

Birlikte koşacak, paintball oynayacak ya da kahve içecek ekip bulmak için hazırlanmış Flutter MVP'si.

## VS Code'da açma

1. VS Code'da **File → Open Folder** seçip bu proje klasörünü aç.
2. Dart ve Flutter eklentilerini yükle.
3. Terminalde `flutter pub get` çalıştır.
4. **Run and Debug** bölümünden `YanYana · Demo` yapılandırmasını başlat veya terminalden `flutter run` çalıştır.

## Demo akışı

Firebase bilgileri eklenmeden uygulama Android emülatörü veya Chrome'da açılır. Giriş ekranındaki demo hesabını kullanarak etkinlik oluşturma, katılım isteği gönderme, isteği kabul etme ve grup sohbetini deneyebilirsin. Demo verileri uygulama kapanınca sıfırlanır.

Android demosu için örnek giriş bilgileri: `demo@yanyana.app` / `YanYana123!`. Bu bilgiler yalnızca yerel demo akışını açar; gerçek bir e-posta hesabı oluşturmaz.

## Google girişi ve ortak etkinlikler

Gerçek Google hesabı ve cihazlar arasında ortak etkinlik/sohbet için Firebase projesi gerekir:

1. Firebase Console'da proje oluştur; Authentication bölümünde **Google** sağlayıcısını aç.
2. Android uygulamasını `tr.etkinlikarkadasi.etkinlik_arkadasi` kimliğiyle ekle. Debug SHA-1 ve SHA-256 parmak izlerini Firebase'e ekle.
3. iOS ve/veya Web uygulamalarını Firebase projesine ekle. Her platform için ayrı Firebase App ID kullanılır.
4. **Firestore Database** oluştur ve Firebase CLI ile bu klasörden kuralları yayımla:

   ```powershell
   firebase deploy --project FIREBASE_PROJECT_ID --only firestore:rules,firestore:indexes
   ```

5. `config/firebase.local.example.json` dosyasını `config/firebase.local.json` adıyla kopyala; Firebase uygulama değerlerini ve Google OAuth istemci kimliklerini ekle. Yerel dosya Git'e eklenmez.
6. VS Code'da `YanYana · Firebase bağlantısı` yapılandırmasıyla uygulamayı başlat.

Google girişi Android, iOS ve Web için bağlandı. Android'de Google OAuth'un çalışması için Firebase'de doğru paket kimliği ve imza parmak izleri kayıtlı olmalıdır; iOS'ta Google URL şeması Xcode'a eklenmelidir. Proje mobil ve Web hedeflerine göre ayarlandı.

İlk Google girişi Firebase Authentication'da hesabı oluşturur ve `users/{uid}` profilini yazar. Etkinlikler, katılım istekleri ve kabul edilen ekibin grup mesajları Cloud Firestore'da saklanır. İstek durumları ve sohbet erişimi `firestore.rules` ile sınırlandırılır.

## Kullanılan paketler

- Flutter / Dart
- Firebase Authentication
- Cloud Firestore
- Google Sign-In
