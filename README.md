# Titik Seduh UAS

Aplikasi Flutter untuk menemukan kafe di Surabaya melalui Surabaya Cafe API. Repositori [ikwfahmi/titik-seduh-uas](https://github.com/ikwfahmi/titik-seduh-uas) memuat pengembangan UAS versi **1.1.0+2**, melanjutkan project [Titik Seduh UTS](https://github.com/ikwfahmi/titik-seduh). Pengguna dapat menelusuri kafe, menyimpan favorit, melihat jarak dari lokasi perangkat, dan mengatur rencana kunjungan.

## Pengembangan UAS

Versi 1.1.0 melanjutkan project UTS dengan lokasi perangkat, perkiraan jarak garis lurus, pengurutan **Terdekat**, serta halaman **Rencana Ngopi**. Dari Detail, pilih **Atur kunjungan**, tentukan tanggal/waktu mendatang, lalu simpan. Rencana dapat diubah, dihapus dengan konfirmasi, dan dibuka petanya. Snapshot nama/alamat kafe membuat rencana tetap terbaca ketika API gagal.

**Gunakan lokasi saya** mengambil satu posisi ketika diminta; **Perbarui lokasi** memperbaruinya. Posisi tidak dilacak di latar belakang dan tidak dikirim ke API kafe. Dataset tetap hanya kafe Surabaya, termasuk saat pengguna berada di kota lain. Jarak bukan jarak rute atau estimasi waktu perjalanan. Kafe tanpa koordinat valid tetap ditampilkan dan ditempatkan terakhir pada urutan Terdekat.

Pengingat lokal tersedia pada Android/iOS, dengan izin diminta saat menyimpan rencana yang menggunakan notifikasi. Penolakan izin tidak menghapus rencana. Android memakai alarm inexact, sehingga penghematan daya atau perangkat mati dapat menunda pengingat. Force-stop menghentikan pengingat sampai aplikasi dibuka kembali; saat dibuka, jadwal mendatang dipasang ulang dengan ID yang sama. Browser menyimpan rencana dan mendukung lokasi pada HTTPS/localhost, tetapi tidak menyediakan notifikasi terjadwal.

Laporan UAS melanjutkan laporan UTS dengan penjelasan tambahan lokasi, jarak, Rencana Ngopi, dan notifikasi. PDF UTS/UAS, sumber laporan, serta pembangun PDF disimpan lokal dan tidak diunggah ke GitHub. Dokumentasi implementasi, tangkapan layar aplikasi, dan bukti runtime tetap tersedia di repositori ini, termasuk [docs/PENGUJIAN.md](docs/PENGUJIAN.md).

## Fitur utama

- Daftar kafe dinamis dari API, menampilkan nama, kategori, wilayah, rating, jumlah ulasan, dan harga.
- Pencarian berdasarkan nama, alamat, wilayah, atau kategori tanpa mengirim ulang HTTP.
- Filter wilayah berdasarkan data API, rating minimal 4, serta informasi buka 24 jam.
- Pengurutan berdasarkan ulasan terbanyak, rating tertinggi, nama A–Z, atau Terdekat setelah lokasi diperoleh.
- Halaman detail berisi alamat, informasi jam, fasilitas, sumber dan tanggal verifikasi data.
- Favorit yang tersimpan secara lokal dan tetap tersedia setelah aplikasi ditutup. Data lengkap kafe tetap memerlukan internet.
- Halaman Rencana Ngopi dengan jadwal kunjungan, edit/hapus, penyimpanan lokal, dan pengingat pada platform yang didukung.
- Tombol Google Maps menggunakan URL dari API atau koordinat sebagai cadangan.
- `FutureBuilder` menangani loading, sukses, respons kosong, dan error. Tersedia tombol coba lagi, muat ulang, serta tarik untuk memuat ulang.
- Layout ponsel dan grid pada layar lebar, termasuk dukungan ukuran teks besar.

## Tampilan

| Jelajahi | Pencarian | Detail | Favorit |
| --- | --- | --- | --- |
| ![Beranda](docs/screenshots/01-beranda-android.png) | ![Pencarian](docs/screenshots/03-pencarian-android.png) | ![Detail](docs/screenshots/04-detail-android.png) | ![Favorit](docs/screenshots/05-favorit-android.png) |

Tangkapan layar di atas mendokumentasikan fitur UTS pada emulator Android API 34 menggunakan data API sebenarnya. Bukti fitur UAS tersedia pada [catatan pengujian](docs/PENGUJIAN.md) dan [tangkapan layar](docs/screenshots/). UI kartun memakai warna krem/cokelat dan ilustrasi gerobak serta cangkir kopi yang digambar langsung menggunakan CustomPainter. Ilustrasi bersifat dekoratif; API tidak menyediakan foto kafe.

## Teknologi dan package

| Teknologi | Versi project | Fungsi |
| --- | --- | --- |
| Flutter | Diuji pada 3.50.2 stable | GUI Material 3, navigasi, FutureBuilder |
| Dart | SDK ^3.13.5 | Model, Future, async/await, filter dan sort |
| http | ^1.6.0 | Permintaan HTTP GET dan pengujian MockClient |
| shared_preferences | ^2.5.6 | Penyimpanan favorit dan rencana kunjungan |
| url_launcher | ^6.3.3 | Membuka Google Maps |
| geolocator | ^14.1.2 | Izin dan GPS perangkat |
| flutter_local_notifications | ^21.0.0 | Pengingat lokal Android/iOS |
| timezone | ^0.11.2 | Instant UTC untuk alarm |
| material_ui | ^1.12.0 | Material resmi dan lokalisasi pada SDK terbaru |
| flutter_test | Flutter SDK | Unit test dan widget test |
| flutter_lints | ^6.0.0 | Analisis kualitas kode |

Implementasi Android `shared_preferences_android` memakai versi **2.5.3** pada lockfile, yang memuat perbaikan startup build release. Hindari mengembalikan lockfile ke 2.5.0.

Versi dependency yang tepat disimpan dalam `pubspec.lock`. Versi UAS diuji pada Flutter **3.50.2** / Dart **3.14.2**. Tidak memerlukan API key, akun, atau backend tambahan.

## Menjalankan aplikasi

1. Pasang Flutter stable yang mendukung Dart 3.13.5 atau lebih baru, Android SDK, dan emulator/perangkat Android dengan USB debugging.
2. Unduh project dan jalankan:

```bash
git clone https://github.com/ikwfahmi/titik-seduh-uas.git
cd titik-seduh-uas
flutter doctor
flutter pub get
flutter devices
flutter run
```

Untuk menjalankan pada Chrome:

```bash
flutter run -d chrome
```

Aplikasi memerlukan koneksi internet untuk mengambil daftar kafe dan membuka peta. Manifest utama memuat INTERNET, ACCESS_COARSE_LOCATION, ACCESS_FINE_LOCATION, POST_NOTIFICATIONS, dan RECEIVE_BOOT_COMPLETED. Izin lokasi/notifikasi diminta saat fiturnya digunakan, tanpa background location atau exact alarm. Desugaring diperlukan untuk alarm Android; konfigurasinya sudah ada pada Gradle.

Konfigurasi awal iOS memuat alasan izin lokasi dan delegate notifikasi, tetapi build/runtime iOS belum diuji. Untuk Swift Package Manager dapat memakai `BYPASS_PERMISSION_LOCATION_ALWAYS=1 flutter build ios` sesuai dokumentasi geolocator agar izin lokasi selalu aktif tidak ikut dibutuhkan.

## Build dan pengujian

```bash
flutter analyze
flutter test
dart run tool/check_api.dart
flutter build apk --debug
flutter build apk --release
flutter build web --no-web-resources-cdn
```

APK debug dihasilkan di `build/app/outputs/flutter-apk/app-debug.apk`; APK release di `build/app/outputs/flutter-apk/app-release.apk`. Build release masih memakai debug signing bawaan untuk pengembangan; siapkan signing key sendiri jika akan diterbitkan ke Play Store.

Hasil pengujian dan langkah reproduksi tersedia di [docs/PENGUJIAN.md](docs/PENGUJIAN.md).

## API dan alur data

Endpoint: [GET /api/cafes](https://surabaya-cafe-api.vercel.app/api/cafes).

```bash
curl https://surabaya-cafe-api.vercel.app/api/cafes
```

Respons berupa **array JSON langsung**, tanpa pembungkus `data`. Saat diperiksa pada 23 Oktober 2026, API mengembalikan 874 kafe pada lima wilayah Surabaya. Jumlah tersebut dapat berubah; aplikasi menghitung jumlah dari respons terbaru.

```text
Halaman dibuka / muat ulang
  → CafeService.fetchCafes()
  → HTTP GET, batas waktu 25 detik, pemeriksaan status 200
  → decode UTF-8 dan JSON
  → Cafe.fromJson() untuk setiap elemen
  → FutureBuilder<List<Cafe>>
  → filter dan pengurutan lokal
  → kartu kafe → halaman detail → Google Maps
```

`Future` dibuat di `initState` dan diganti hanya ketika pengguna memuat ulang. Pengetikan, filter, perubahan favorit, dan pengurutan berdasarkan lokasi tidak membuat permintaan HTTP tambahan. `Coordinates.distanceTo()` menghitung jarak garis lurus dengan rumus Haversine menggunakan `dart:math`; geolocator menangani izin dan pengambilan GPS. Rencana membaca snapshot lokal secara mandiri dari hasil API. Penjelasan struktur model, contoh JSON, dan cara kerja aplikasi tersedia di [docs/IMPLEMENTASI.md](docs/IMPLEMENTASI.md).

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
├── assets/
│   └── branding/
├── android/
├── ios/
├── web/
├── pubspec.yaml
└── README.md
```

## Batasan data

- Jam operasional merupakan teks dari API, bukan status buka real time. Filter 24 jam hanya mencocokkan teks “24 jam” dan mengecualikan kafe berstatus tutup sementara.
- Fasilitas, deskripsi, harga, dan atribut lainnya dapat kosong. Aplikasi tidak mengarang informasi pengganti.
- Beberapa alamat dari API masih berupa kategori tempat. Aplikasi menampilkan data sumber dan menyediakan tautan peta untuk pemeriksaan lebih lanjut.
- Rating, status verifikasi, dan tanggal verifikasi mengikuti API; badge verifikasi bukan klaim verifikasi mandiri oleh pengembang.
- Favorit disimpan sebagai ID di perangkat/browser ini, tanpa sinkronisasi antarperangkat dan tanpa cache offline daftar kafe.
- Rencana menyimpan snapshot minimum kafe dan waktu UTC pada perangkat ini. SharedPreferences cocok untuk kebutuhan lokal sederhana, tanpa transaksi database atau backup server. Browser privat atau menghapus data aplikasi dapat menghapus rencana/favorit.

## Referensi

- [Flutter: mengambil data dari internet](https://docs.flutter.dev/cookbook/networking/fetch-data)
- [Flutter: FutureBuilder](https://api.flutter.dev/flutter/widgets/FutureBuilder-class.html)
- [Dart: asynchronous programming](https://dart.dev/libraries/async/async-await)
- [Package http](https://pub.dev/packages/http)
- [Package shared_preferences](https://pub.dev/packages/shared_preferences)
- [Package url_launcher](https://pub.dev/packages/url_launcher)
- [Surabaya Cafe API](https://surabaya-cafe-api.vercel.app/)
