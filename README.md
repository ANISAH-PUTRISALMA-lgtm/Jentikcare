# JentikCare

Aplikasi Flutter untuk pencatatan dan pemantauan pemeriksaan jentik nyamuk di lingkungan warga.

## Fitur

- Login/profil kader dan wilayah tugas.
- Dashboard ringkasan total rumah, temuan positif, dan Angka Bebas Jentik (ABJ).
- Tambah, baca, ubah, hapus, dan cari data pemeriksaan.
- Filter daftar berdasarkan status Semua, Aman, dan Positif.
- Detail pemeriksaan dan konfirmasi sebelum penghapusan.
- Pengaturan nama kader, wilayah, nomor WhatsApp, serta tema terang/gelap.
- Penghitung wadah sebagai praktik state management `setState()`.
- Penyimpanan profil dan tema menggunakan Shared Preferences.
- Penyimpanan data pemeriksaan menggunakan SQLite melalui `sqflite`.

## Struktur source code

```text
lib/
├── database/
│   └── db_helper.dart
├── models/
│   └── pemeriksaan.dart
├── repository/
│   ├── pemeriksaan_repository.dart
│   ├── pengaturan_repository.dart
│   └── shared_preferences_pemeriksaan_repository.dart
├── views/
│   ├── counter_wadah_page.dart
│   ├── dashboard_page.dart
│   ├── detail_page.dart
│   ├── form_page.dart
│   ├── login_page.dart
│   └── pengaturan_page.dart
└── main.dart
```

## Menjalankan aplikasi

1. Pasang Flutter SDK dan Android Studio/Android SDK.
2. Buka folder proyek ini pada VS Code.
3. Jalankan `flutter pub get`.
4. Hubungkan emulator atau perangkat Android dengan USB debugging aktif.
5. Jalankan `flutter run`.

Untuk Windows, Linux, dan macOS, proyek menginisialisasi `sqflite_common_ffi`. Pada Android/iOS digunakan driver `sqflite` bawaan. Implementasi web pada `DbHelper` menyimpan data pemeriksaan dalam JSON Shared Preferences sebagai fallback karena target latihan SQLite pada Jobsheet 9 adalah perangkat Android.

## Pemetaan Jobsheet 6–10

- **Jobsheet 6:** Named route `/`, `/dashboard`, `/form`; push/pop; hasil form dikembalikan dengan `Navigator.pop`; validasi nama pemilik, alamat, jumlah penampungan, dan nama kader.
- **Jobsheet 7:** `StatefulWidget`, `setState`, penghitung wadah, daftar dinamis, filter Semua/Aman/Positif, statistik dari data aktual, dan dialog konfirmasi hapus.
- **Jobsheet 8:** Shared Preferences untuk profil/tema; `SharedPreferencesPemeriksaanRepository` disertakan sebagai latihan penyimpanan daftar objek JSON dengan operasi CRUD.
- **Jobsheet 9:** Model `Pemeriksaan`, `DbHelper`, pembuatan tabel SQLite, `insert`, `query`, dan `rawQuery` untuk menghitung jumlah data.
- **Jobsheet 10:** `PemeriksaanRepository`, operasi CRUD SQLite dengan `where`/`whereArgs`, pencarian terikat parameter, form tambah/edit, validasi, dan konfirmasi hapus.

## Pemeriksaan dan pengujian

Setelah membuka proyek, jalankan:

```bash
flutter pub get
flutter analyze
flutter test
```

Uji manual di perangkat Android: buat laporan, cari data, ubah laporan, hapus dengan konfirmasi, lalu tutup dan buka aplikasi kembali untuk memastikan data SQLite tetap tersimpan.
