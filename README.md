# Kebiasaanku

Aplikasi Flutter untuk mencatat kebiasaan, streak, dan pengingat.

## Menjalankan dan menguji

```powershell
flutter pub get
flutter run
flutter test
flutter test integration_test/app_test.dart -d <device-id>
```

Tes integrasi memerlukan perangkat Android yang terhubung. Lihat ID perangkat
dengan `flutter devices`.

## Notifikasi FCM

Aktifkan **Notifikasi push** dari halaman Pengaturan. Setelah izin diberikan,
token perangkat disimpan di `users/{uid}/devices/{encoded-token}` dengan field
`token` dan `updatedAt`. Token diperbarui saat Firebase menerbitkan token baru
dan dihapus dari akun saat pengguna keluar atau menonaktifkan notifikasi.

Aturan pemilik untuk `habits` dan `devices` ada di `firestore.rules` dan
didaftarkan di `firebase.json`. Tinjau aturan tersebut, lalu deploy ke project
Firebase yang benar dengan:

```powershell
firebase deploy --only firestore:rules --project kebiasaanku-1946d
```

Deploy ini hanya menerbitkan Firestore Rules, tidak mengubah data. Jangan
mengganti aturan keamanan dengan aturan terbuka.

Pesan FCM dengan payload notifikasi ditampilkan Android ketika aplikasi di
latar belakang atau ditutup. Ketika aplikasi terbuka, aplikasi menampilkan
notifikasi lokal. Untuk mengirim pesan dari server, gunakan Firebase Admin SDK
di backend tepercaya; jangan simpan kredensial server di aplikasi.

## Android release

Versi saat ini didefinisikan di `pubspec.yaml` (`1.0.0+1`). Splash screen
Android memakai ikon aplikasi. `android/app/build.gradle.kts` saat ini masih
menunggu signing key release. Application ID saat ini
`com.example.kebiasaanku`; ubah hanya bila ID final sudah didaftarkan di Firebase.

Buat upload keystore baru melalui Android Studio **Build > Generate Signed
Bundle / APK > Create new key store**. Simpan keystore dan cadangannya di lokasi
aman di luar repository. Isi `android/key.properties` secara lokal (file ini
diabaikan Git):

```properties
storePassword=<password-keystore>
keyPassword=<password-key>
keyAlias=<alias-key>
storeFile=C:\\path\\to\\upload-keystore.jks
```

Jangan kirim password keystore ke chat atau commit file keystore. Gradle menolak
build release bila file/konfigurasi signing belum lengkap.

Setelah signing release dikonfigurasi:

```powershell
flutter build apk --release
flutter build appbundle --release
```

APK dan AAB release akan dibuat di `build/app/outputs/`.
