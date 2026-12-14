# Titik Seduh UAS

Aplikasi Flutter untuk menelusuri kafe Surabaya, menyimpan favorit, melihat perkiraan jarak, dan mengatur kunjungan dengan pengingat lokal. Versi **1.1.1+3** pada repositori [ikwfahmi/titik-seduh-uas](https://github.com/ikwfahmi/titik-seduh-uas) melanjutkan aplikasi Titik Seduh dari UTS untuk **Pemrograman Mobile kelas C** dan **Praktikum Pemrograman Mobile kelas H**.

## Halaman baru di UAS

Pilih **Rencana** di bilah navigasi bawah dari **Jelajahi** atau **Favorit**. Jika belum ada jadwal, tombol **Pilih kafe** membawa pengguna kembali ke Jelajahi. Untuk membuat kunjungan pertama, buka Detail sebuah kafe lalu pilih **Atur kunjungan**. Setelah disimpan, tutup Detail dan buka tab **Rencana** untuk melihat jadwal.

| 1. Jelajahi | 2. Rencana kosong | 3. Pilih kafe |
| --- | --- | --- |
| ![Tab Jelajahi dengan tiga tujuan navigasi](docs/screenshots/uas-08-web-jelajahi.png) | ![Tombol Pilih kafe pada Rencana kosong](docs/screenshots/uas-09-web-rencana-kosong.png) | ![Breeze Bean Coffee di urutan Terdekat](docs/screenshots/uas-05-web-terdekat.png) |

| 4. Detail | 5. Atur kunjungan | 6. Rencana tersimpan |
| --- | --- | --- |
| ![Tombol Atur kunjungan pada Detail](docs/screenshots/uas-10-web-detail.png) | ![Editor jadwal Breeze Bean Coffee](docs/screenshots/uas-11-web-editor.png) | ![Jadwal, status, dan tombol Ubah jadwal pada Rencana](docs/screenshots/uas-06-web-rencana.png) |

Alur ini direkam di Chromium pada 14 Desember 2026 dengan ukuran layar 390 × 844 piksel. Aplikasi mengambil daftar kafe satu kali. Halaman Rencana membaca jadwal dari perangkat sehingga tetap bisa dibuka saat API gagal.

## Tampilan Android

Tangkapan layar berikut berasal dari APK rilis **1.1.1+3** di emulator Android **API 34** pada 14 Desember 2026. Aplikasi memakai data API asli dan posisi uji di Surabaya.

| Lokasi dan kafe terdekat | Atur kunjungan |
| --- | --- |
| ![Daftar kafe Android dengan pengurutan Terdekat dan jarak dari lokasi perangkat](docs/screenshots/uas-01-terdekat-android.png) | ![Editor tanggal, waktu, dan pengingat kunjungan pada Android](docs/screenshots/uas-02-editor-android.png) |

| Rencana Ngopi | Notifikasi kunjungan |
| --- | --- |
| ![Rencana kunjungan tersimpan dengan aksi ubah jadwal dan buka peta](docs/screenshots/uas-03-rencana-android.png) | ![Pengingat Titik Seduh diterima di panel notifikasi Android](docs/screenshots/uas-04-notifikasi-android.png) |

Untuk kunjungan pukul 17.10 WIB, Android menampilkan pengingat pukul 17.11.13 saat aplikasi berada di latar belakang. Ketukan pada notifikasi [membuka Rencana](docs/screenshots/uas-12-notifikasi-dibuka-android.png). Waktu pengiriman mengikuti kebijakan sistem.

## Tampilan web pada layar lebar

![Titik Seduh UAS pada layar web lebar, menampilkan pencarian, filter, kontrol lokasi, dan navigasi Rencana](docs/screenshots/uas-07-web-lebar.png)

Versi web mendukung pencarian, lokasi browser yang diizinkan, Favorit, dan penyimpanan Rencana. Pengingat sistem terjadwal tidak tersedia pada browser. Screenshot web dan bukti interaksi terbaru dicatat pada [hasil pengujian](docs/PENGUJIAN.md).

<details>
<summary>Dokumentasi fitur dasar dari tahap UTS</summary>

| Jelajahi | Pencarian | Detail | Favorit |
| --- | --- | --- | --- |
| ![Beranda tahap UTS](docs/screenshots/01-beranda-android.png) | ![Pencarian tahap UTS](docs/screenshots/03-pencarian-android.png) | ![Detail kafe tahap UTS](docs/screenshots/04-detail-android.png) | ![Favorit tahap UTS](docs/screenshots/05-favorit-android.png) |

Screenshot ini mendokumentasikan tahap UTS. Fungsi dasarnya diteruskan pada versi UAS, dengan navigasi Rencana dan kontrol lokasi seperti pada galeri utama di atas.

</details>

Antarmuka mempertahankan warna krem, cokelat, terakota, serta ilustrasi gerobak dan cangkir kopi dari UTS. Ilustrasi digambar secara lokal menggunakan `CustomPainter` dan bersifat dekoratif. API tidak menyediakan foto kafe.

## Perubahan dari UTS ke UAS

| Bagian | UTS | UAS |
| --- | --- | --- |
| Penelusuran | API, pencarian, filter, Detail, Favorit, Google Maps | Dipertahankan |
| Lokasi | Tautan lokasi tujuan | Ditambah satu posisi perangkat atas tindakan pengguna |
| Jarak dan pengurutan | Ulasan, rating, nama | Ditambah perkiraan jarak garis lurus dan urutan **Terdekat** |
| Halaman | Jelajahi, Favorit, Detail | Ditambah **Rencana Ngopi** |
| Jadwal kunjungan | Belum tersedia | Buat, baca, ubah, dan hapus rencana dengan penyimpanan lokal |
| Pengingat | Belum tersedia | Notifikasi lokal pada platform yang didukung |
| Ketahanan rencana | Belum tersedia | Snapshot informasi kafe tetap terbaca ketika API gagal |

Repositori ini memuat kode sumber aplikasi, [dokumentasi implementasi](docs/IMPLEMENTASI.md), [hasil pengujian](docs/PENGUJIAN.md), dan [tangkapan layar](docs/screenshots/).

## Cara menggunakan

1. Buka **Jelajahi**, cari nama/alamat kafe, lalu gunakan filter wilayah, **Rating 4+**, atau **Buka 24 jam** sesuai kebutuhan. Pencarian juga mencakup wilayah dan kategori.
2. Pilih **Gunakan lokasi saya** dan izinkan lokasi untuk melihat jarak serta urutan **Terdekat**. **Perbarui lokasi** mengambil posisi baru; lokasi tidak diperbarui otomatis saat pengguna bergerak.
3. Buka Detail untuk membaca alamat, jam, fasilitas, harga, dan rating. Ikon simpan memasukkan kafe ke **Favorit**; tombol peta membuka Google Maps.
4. Pilih **Atur kunjungan**, tentukan tanggal/waktu mendatang, pilih penggunaan pengingat, lalu **Simpan rencana**. Izin notifikasi diminta ketika menyimpan rencana yang memakai pengingat.
5. Kembali dari Detail dan buka **Rencana** untuk melihat jadwal, **Ubah jadwal**, **Buka peta**, atau hapus dengan konfirmasi. Satu kafe memiliki paling banyak satu rencana. Mengatur ulang kunjungannya memperbarui jadwal yang sama.

Penolakan izin lokasi tetap memungkinkan pencarian biasa. Penolakan izin notifikasi tetap menyimpan rencana, dengan status pengingat belum aktif. Kondisi loading, error, hasil kosong, dan kegagalan penyimpanan ditampilkan melalui pesan serta tindakan yang sesuai.

## Platform dan penyimpanan

| Platform | Kemampuan | Status pemeriksaan |
| --- | --- | --- |
| Android | Penelusuran, Favorit, GPS, Rencana, dan pengingat lokal | APK rilis diuji pada emulator API 34 dan ponsel Android 17 (API 37) |
| Web | Penelusuran, Favorit, lokasi pada HTTPS/localhost, dan Rencana; tanpa pengingat terjadwal | Build dan runtime Chromium diperiksa |
| iOS | Konfigurasi lokasi dan notifikasi telah disiapkan | Build/runtime belum diuji |

Lokasi diambil satu kali atas tindakan pengguna, hanya dipakai di memori, tidak dilacak di latar belakang, dan tidak dikirim ke API kafe. Dataset tetap hanya kafe Surabaya. Jarak merupakan perkiraan garis lurus, bukan jarak rute atau waktu perjalanan; kafe tanpa koordinat valid ditempatkan terakhir pada urutan Terdekat.

Favorit menyimpan ID kafe; data lengkapnya tetap memerlukan API. Rencana menyimpan snapshot minimum kafe dan waktu UTC, lalu menampilkan jadwal menurut zona perangkat. Rencana dapat dibaca, diubah, dan dihapus ketika API gagal. Penyimpanan ini tidak menyediakan cache seluruh daftar kafe, akun, sinkronisasi antarperangkat, atau backup server. Menghapus data aplikasi/browser dapat menghapus Favorit dan Rencana.

Android memakai `inexactAllowWhileIdle`, sehingga penghematan daya dapat menunda pengingat. Force-stop menghentikan alarm sampai aplikasi dibuka kembali; rencana mendatang dengan pengingat dipilih dan izin aktif dipasang ulang memakai ID yang sama. Mengubah atau menghapus rencana membatalkan alarm sebelumnya. Tidak diperlukan izin background location atau exact alarm.

## Teknologi dan package

Lingkungan pemeriksaan terakhir: **Flutter 3.50.2 stable** dan **Dart 3.14.2**. Gunakan SDK tersebut untuk mengikuti hasil build yang telah diverifikasi. Batas SDK Dart pada `pubspec.yaml` adalah `^3.13.5`; versi dependency yang tepat dicatat pada `pubspec.lock`.

| Package | Batas versi project | Fungsi |
| --- | --- | --- |
| material_ui | ^1.12.0 | Material, navigasi, dan komponen antarmuka |
| flutter_localizations | Flutter SDK | Pemilih tanggal/waktu berbahasa Indonesia |
| http | ^1.6.0 | HTTP GET dan MockClient untuk pengujian |
| shared_preferences | ^2.5.6 | Favorit dan rencana lokal |
| url_launcher | ^6.3.3 | Membuka Google Maps |
| geolocator | ^14.1.2 | Izin dan posisi perangkat |
| flutter_local_notifications | ^21.0.0 | Pengingat lokal Android/iOS |
| timezone | ^0.11.2 | Waktu UTC untuk penjadwalan |
| shared_preferences_platform_interface | ^2.4.1 | Simulasi kegagalan penyimpanan dalam pengujian |
| flutter_test / flutter_lints | Flutter SDK / ^6.0.0 | Unit/widget test dan analisis kode |

`shared_preferences_android` tetap dikunci pada **2.5.3** di lockfile setelah perbaikan startup APK release. Aplikasi tidak memerlukan API key, akun, atau backend tambahan.

## Menjalankan aplikasi

Siapkan Flutter **3.50.2**, Android SDK, serta emulator/perangkat Android untuk target Android. Gunakan Chrome untuk target web.

```bash
git clone https://github.com/ikwfahmi/titik-seduh-uas.git
cd titik-seduh-uas
flutter doctor
flutter pub get
flutter devices
flutter run
```

Untuk Chrome:

```bash
flutter run -d chrome
```

Koneksi internet diperlukan untuk mengambil daftar kafe dan membuka peta. Manifest utama Android memuat INTERNET, ACCESS_COARSE_LOCATION, ACCESS_FINE_LOCATION, POST_NOTIFICATIONS, dan RECEIVE_BOOT_COMPLETED. Konfigurasi desugaring untuk alarm sudah tersedia pada Gradle. Izin lokasi/notifikasi diminta saat fiturnya digunakan.

## Build dan pengujian

Pemeriksaan **14 Desember 2026** mencakup analisis, pengujian otomatis, API, APK rilis, dan versi web. Uji APK debug dan beberapa skenario emulator dilakukan pada **7 Desember 2026**.

| Pemeriksaan | Hasil |
| --- | --- |
| `flutter analyze` | Tidak ada isu analisis |
| `flutter test` | Seluruh **60 pengujian lulus**, termasuk navigasi dari Favorit ke Rencana saat API gagal |
| Permintaan langsung ke API | HTTP 200, 874 kafe dari lima wilayah |
| Android debug/release dan Flutter Web | Build berhasil |
| Emulator Android API 34 | Lokasi, penyimpanan, ubah dan hapus jadwal, pengiriman dan ketukan notifikasi, serta Google Maps diperiksa |
| Ponsel Android 17 | APK diperbarui tanpa mencopot aplikasi. Versi dan SHA-256 cocok, daftar kafe tampil dan Android mencatat alarm kunjungan. Pengiriman notifikasi diuji di emulator. |
| Chromium | Alur Jelajahi hingga Rencana memakai satu GET. Jadwal masih dapat dibuka dan disimpan kembali setelah pemuatan ulang dengan simulasi HTTP 503 |

Jumlah kafe mengikuti respons API pada saat pemeriksaan dan dapat berubah. Pengujian iOS belum dilakukan. Langkah, bukti, dan batas pemeriksaan tersedia di [docs/PENGUJIAN.md](docs/PENGUJIAN.md).

```bash
flutter analyze
flutter test
dart run tool/check_api.dart
flutter build apk --debug
flutter build apk --release
flutter build web --no-web-resources-cdn
```

APK dihasilkan pada `build/app/outputs/flutter-apk/app-debug.apk` dan `build/app/outputs/flutter-apk/app-release.apk`. Build release masih menggunakan debug signing untuk pengembangan; signing distribusi belum disiapkan. Output web berada pada `build/web/`.

Untuk memasang APK rilis pada satu ponsel Android yang sudah terhubung melalui ADB, jalankan perintah berikut dari direktori proyek.

```bash
adb devices
adb install -r build/app/outputs/flutter-apk/app-release.apk
adb shell am start -W -n com.example.uts/.MainActivity
```

Opsi `-r` mempertahankan data saat memperbarui aplikasi dengan tanda tangan yang sama.

## API dan alur data

Sumber data: [Surabaya Cafe API, GET /api/cafes](https://surabaya-cafe-api.vercel.app/api/cafes). Respons berupa **array JSON langsung**, tanpa pembungkus `data`.

```text
Buka halaman / muat ulang
  -> CafeService.fetchCafes()
  -> HTTP GET, timeout 25 detik, pemeriksaan status 200
  -> decode UTF-8 dan JSON
  -> Cafe.fromJson() untuk setiap elemen
  -> FutureBuilder<List<Cafe>>
  -> pencarian, filter, dan pengurutan lokal
  -> kartu kafe -> Detail -> Google Maps / Atur kunjungan
```

`Future` dibuat di `initState` dan diganti ketika pengguna memuat ulang. Pengetikan, filter, Favorit, dan pengurutan lokasi tidak membuat GET tambahan. `Coordinates.distanceTo()` menghitung jarak melalui rumus Haversine dengan `dart:math`; geolocator menangani izin serta posisi perangkat. Rencana membaca snapshot lokal secara terpisah dari hasil API.

## Struktur project

```text
.
├── lib/
│   ├── main.dart
│   ├── app.dart
│   ├── models/
│   │   ├── cafe.dart
│   │   ├── cafe_query.dart
│   │   ├── coordinates.dart
│   │   └── visit_plan.dart
│   ├── services/
│   │   ├── cafe_service.dart
│   │   ├── favorites_store.dart
│   │   ├── location_service.dart
│   │   ├── notification_service.dart
│   │   └── visit_store.dart
│   ├── screens/
│   │   ├── home_screen.dart
│   │   ├── cafe_detail_screen.dart
│   │   └── visit_screen.dart
│   ├── widgets/
│   │   ├── map_button.dart
│   │   ├── visit_editor.dart
│   │   └── ...
│   └── theme/
│       └── app_theme.dart
├── test/
├── docs/
│   ├── IMPLEMENTASI.md
│   ├── PENGUJIAN.md
│   ├── screenshots/
│   └── superpowers/
├── tool/
│   └── check_api.dart
├── assets/branding/
├── android/
├── ios/
├── web/
├── pubspec.yaml
└── README.md
```

## Batasan data

- Jam operasional mengikuti teks API, bukan status buka real time. Filter 24 jam mencocokkan teks “24 jam” dan mengecualikan kafe berstatus tutup sementara.
- Harga, fasilitas, deskripsi, atau informasi lain dapat kosong. Aplikasi tidak mengarang informasi pengganti.
- Jika kolom alamat mengulang kategori tempat, Detail menampilkan “Alamat belum tersedia”. Kartu kunjungan baru menampilkan wilayah kafe. Tombol peta tetap tersedia jika ada tautan atau koordinat yang valid.
- Rating, status verifikasi, dan tanggal verifikasi mengikuti sumber API; badge bukan klaim verifikasi mandiri pengembang.
- SharedPreferences digunakan untuk penyimpanan lokal sederhana, tanpa transaksi database atau jaminan durabilitas setelah perangkat kehilangan daya.

## Referensi

- [Flutter: mengambil data dari internet](https://docs.flutter.dev/cookbook/networking/fetch-data)
- [Flutter NavigationBar](https://api.flutter.dev/flutter/material/NavigationBar-class.html)
- [Flutter Navigator](https://api.flutter.dev/flutter/widgets/Navigator-class.html)
- [Flutter FutureBuilder](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html)
- [Dart: asynchronous programming](https://dart.dev/libraries/async/async-await)
- [http](https://pub.dev/packages/http)
- [shared_preferences](https://pub.dev/packages/shared_preferences)
- [url_launcher](https://pub.dev/packages/url_launcher)
- [geolocator](https://pub.dev/packages/geolocator)
- [flutter_local_notifications](https://pub.dev/packages/flutter_local_notifications)
- [timezone](https://pub.dev/packages/timezone)
- [material_ui](https://pub.dev/packages/material_ui)
- [Surabaya Cafe API](https://surabaya-cafe-api.vercel.app/)
