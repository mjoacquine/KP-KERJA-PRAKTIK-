# Sistem Rekam Medis Fasyankes dr. Irwan

## Menyiapkan Firebase

Firebase harus dikonfigurasi untuk setiap platform yang akan dijalankan.
`lib/firebase_options.dart` yang ada di repositori saat ini hanya berisi
konfigurasi satu aplikasi Firebase; buat ulang file tersebut untuk target
desktop sebelum menjalankan aplikasi:

```powershell
dart pub global activate flutterfire_cli
firebase login
flutterfire configure --project=your-firebase-project-id --platforms=windows,macos
flutter pub get
```

Ganti `your-firebase-project-id` dengan ID proyek Firebase Fasyankes. Jika aplikasi juga
dijalankan di web atau platform lain, sertakan platform tersebut pada opsi
`--platforms`. Jangan menyalin `appId` web untuk menggantikan konfigurasi app
Windows atau macOS.

Di Firebase Console:

1. Aktifkan metode masuk **Email/Password** di Authentication dan buat akun staf.
2. Buat dokumen Firestore `users/{uid}` dengan `{uid}` sama dengan UID akun
   Firebase Authentication. Dokumen minimal harus memiliki `role` bernilai
   `dokter` atau `perawat`; field yang digunakan aplikasi adalah `username`,
   `email`, `namaLengkap`, dan `role`.
3. Atur Firestore Security Rules agar pengguna terautentikasi hanya dapat
   membaca profil yang diperlukan. Jika aturan menolak pembacaan profil,
   aplikasi akan menampilkan pesan akses Firestore.

Form login menerima email dan kata sandi Firebase. Akun yang berhasil
terautentikasi tetapi tidak memiliki profil Firestore yang valid tidak akan
dibiarkan dalam keadaan login.
