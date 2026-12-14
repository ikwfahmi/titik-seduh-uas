# Catatan implementasi Titik Seduh UAS

## Pengembangan pada UAS

Versi **1.1.1+3** pada repositori [ikwfahmi/titik-seduh-uas](https://github.com/ikwfahmi/titik-seduh-uas) menambah navigasi Rencana, lokasi perangkat, jarak garis lurus, urutan Terdekat, dan notifikasi kunjungan. Halaman Rencana dapat dibuka dari Jelajahi maupun Favorit. Hasil pemeriksaan tersedia di [pengujian aplikasi](PENGUJIAN.md).

`Coordinates` memvalidasi rentang dan angka finite. `Cafe.coordinates` menghasilkan null jika sumber tidak valid, termasuk untuk fallback tautan peta. `Coordinates.distanceTo()` memakai rumus Haversine melalui `dart:math` dengan jari-jari bumi 6.371.000 meter, sehingga model tetap dapat dipakai oleh pemeriksaan API melalui Dart CLI. `filterCafes(..., origin:)` mengurutkan jarak tanpa request HTTP tambahan; koordinat kosong ditempatkan terakhir. Geolocator dipakai oleh `LocationService.locate()` untuk memeriksa GPS/izin dan mengambil satu posisi, dengan batas waktu keseluruhan 20 detik. Home hanya memanggilnya ketika tombol lokasi ditekan, menyimpan posisi di memori, serta menampilkan waktu pengambilan dan keadaan gagal.

`VisitPlan` menyimpan snapshot minimum Cafe, waktu UTC, ID alarm 32 bit positif, dan pilihan pengingat. `VisitStore` menggunakan kunci `titik_seduh_visit_plans`, terpisah dari favorit UTS. Satu kafe memiliki satu rencana. Store mengunci mutasi, menolak jadwal lampau, membatalkan alarm lama sebelum edit/hapus, dan memulihkannya jika persistensi gagal. Jika proses tulis gagal, `VisitStore` dan `FavoritesStore` memuat ulang cache `SharedPreferences` agar perubahan yang gagal tidak ikut terbaca saat data dibuka kembali.

`NotificationService` menginisialisasi plugin tanpa prompt startup, memeriksa izin/pending alarm, serta menjadwalkan instant melalui `TZDateTime.from(..., UTC)`. Android memakai `inexactAllowWhileIdle` dan receiver boot. Refresh pemulihan memasang ulang seluruh rencana mendatang dengan ID yang sama, karena cache plugin dapat bertahan setelah force-stop menghapus alarm sistem. Rencana lampau tidak dijadwalkan ulang oleh Dart. Receiver bawaan Android dapat menyampaikan pengingat yang tertunda saat perangkat dihidupkan lagi; ini mengikuti kebijakan notifikasi inexact dan dijelaskan sebagai batasan.

`VisitScreen` membaca store lokal secara mandiri dari Future daftar kafe, dengan pemeriksaan status tiap menit saat halaman dibuka. `showVisitEditor` dipakai oleh Detail dan Rencana, menggunakan pemilih tanggal dan waktu berbahasa Indonesia. Formulir mengatur detik dan pecahan detik ke nol agar waktu yang disimpan sesuai dengan menit yang dipilih. `MapButton` menyatukan pembukaan peta dan opsi salin tautan. Mengetuk notifikasi menutup route di atas Home lalu membuka Rencana. Pada browser atau platform tanpa alarm, editor tetap menyimpan rencana dan menjelaskan batasan notifikasi.

Material diimpor melalui `material_ui` mengikuti deprecation SDK Flutter baru. Warna teks sekunder dan aksen diperkuat untuk kontras AA; identitas krem/cokelat, ilustrasi, dan tata letak UTS diteruskan. Android Gradle Plugin 9.1.1 memenuhi minimum Flutter 3.50.2; desugaring 2.1.4 dipakai untuk alarm. Build tool masih memberi peringatan dukungan versi mendatang pada Gradle/AGP/Kotlin yang tersedia, tanpa melewati validasi dependensi.

Dokumen ini menjelaskan arsitektur, antarmuka, dan alur pengambilan data aplikasi. Tangkapan layar ada di folder `screenshots/`; hasil pengujian tersedia di [PENGUJIAN.md](PENGUJIAN.md).

## Gambaran aplikasi dan tujuan

Titik Seduh membantu mahasiswa, warga, dan pengunjung Surabaya menemukan kafe berdasarkan wilayah, rating, jumlah ulasan, dan kisaran harga. Pengguna dapat mencari tempat, memeriksa detailnya, menyimpan favorit, lalu membuka lokasinya melalui Google Maps. Seluruh informasi kafe berasal dari Surabaya Cafe API; aplikasi tidak menyediakan akun, pemesanan, ulasan baru, atau perubahan data server.

## Persiapan project

Project menggunakan Flutter dan Dart dengan nama aplikasi **TITIK SEDUH**. Package `http` menangani GET, `shared_preferences` menyimpan favorit dan rencana, serta `url_launcher` membuka peta. Tambahan UAS memakai geolocator untuk GPS, flutter_local_notifications untuk alarm lokal, dan timezone untuk penjadwalan instant UTC. `flutter_test` dan `flutter_lints` dipakai untuk verifikasi. Perintah menjalankan, build, serta struktur folder tersedia pada [README](../README.md).

## Desain antarmuka

Tema menggunakan latar krem, teks cokelat, dan aksen terakota. Halaman utama memuat identitas aplikasi, ilustrasi dekoratif, kontrol lokasi, pencarian, filter wilayah/rating/24 jam, pengurutan, dan daftar kartu. Navigasi bawah berpindah antara Jelajahi, Favorit, dan Rencana. Pada layar lebar kartu menjadi grid; pada ponsel menjadi daftar vertikal. Halaman detail dibuka menggunakan Navigator dan MaterialPageRoute, dengan aksi Atur kunjungan untuk membuka editor jadwal.

Tangkapan layar fitur dasar UTS:

1. **Halaman Jelajahi** — `screenshots/01-beranda-android.png`: daftar dinamis dan kontrol pencarian/filter. Jumlah tempat mengikuti respons API.
2. **Hasil pencarian kafe** — `screenshots/03-pencarian-android.png`: pencarian Kollabora menghasilkan satu tempat dari data API pada saat pengujian.
3. **Halaman detail kafe** — `screenshots/04-detail-android.png`: nama lengkap, rating, harga, alamat, informasi jam, dan tombol peta.
4. **Halaman Favorit** — `screenshots/05-favorit-android.png`: kafe yang disimpan pada perangkat dan tetap tersedia setelah aplikasi dibuka kembali.

Screenshot Android di atas diambil pada emulator API 34 dengan resolusi 1080 × 1920. Antarmuka menggunakan gerobak kopi kartun dan pola biji kopi yang digambar lokal. Screenshot fitur UAS memakai awalan `uas-`; nama awal tanpa awalan tersebut mendokumentasikan fitur UTS. Bukti fitur UAS dirujuk dalam [PENGUJIAN.md](PENGUJIAN.md).

## Struktur API

URL: `https://surabaya-cafe-api.vercel.app/api/cafes`, metode GET, respons berupa array JSON. Contoh ringkas satu rekaman aktual saat pemeriksaan 23 Oktober 2026:

```json
[
  {
    "id": 1944265036,
    "name": "'DUDU_Zone' CAFE",
    "category": "Kafe",
    "area": "Surabaya Barat",
    "address": "Jl. Tandes Lor Gg. Lebar No.88a",
    "latitude": -7.2611348,
    "longitude": 112.6869688,
    "price_range": "",
    "opening_hours": "Tutup pukul 23.30",
    "facilities": [],
    "gmaps_rating": 3,
    "gmaps_review_count": 2,
    "verified": true
  }
]
```

Contoh dipersingkat untuk pembahasan; respons lengkap juga memuat atribut lain seperti URL Google Maps, status operasional, dan tanggal verifikasi. Pada pemeriksaan tersebut terdapat 874 rekaman. Semua atribut deskripsi dan fasilitas kosong, sehingga aplikasi menampilkan keterangan fasilitas belum tersedia serta menyembunyikan bagian deskripsi yang kosong.

## Pengambilan dan pengolahan

Potongan berikut berasal dari service aplikasi. `await` menunggu respons tanpa memblokir antarmuka. Timeout membatasi waktu tunggu, status HTTP diperiksa sebelum parsing, dan model mengubah nama kolom JSON menjadi atribut Dart.

```dart
final response = await _client.get(
  endpoint,
  headers: {'Accept': 'application/json'},
).timeout(timeout);
if (response.statusCode != 200) {
  throw CafeApiException(
    'Server belum dapat memuat data (HTTP ${response.statusCode}). Silakan coba lagi.',
  );
}
final json = jsonDecode(utf8.decode(response.bodyBytes));
```

Setelah validasi array dan objek, setiap elemen diteruskan ke `Cafe.fromJson`. Model mewajibkan ID dan nama yang valid, mengonversi angka dengan aman, memproses daftar fasilitas, serta memberi nilai kosong pada atribut opsional. Aplikasi hanya menampilkan rating yang lebih besar dari 0 dan tidak melebihi 5. Nilai lain ditandai “Belum dinilai”. Jika isi kolom alamat mengulang kategori, model mengosongkan alamat. Detail menjelaskan bahwa alamat belum tersedia dan kartu rencana baru menampilkan wilayah. Implementasi lengkap tersedia di `lib/models/cafe.dart` dan `lib/services/cafe_service.dart`.

## Asynchronous programming dan FutureBuilder

`_cafes = _service.fetchCafes()` dijalankan di `initState`, bukan di `build`. Future disimpan agar pencarian dan perubahan filter tidak mengulang HTTP. `FutureBuilder<List<Cafe>>` pada `home_screen.dart` menentukan tampilan berdasarkan snapshot:

| Kondisi | Tampilan |
| --- | --- |
| ConnectionState belum done | Indikator loading dan pesan menunggu |
| hasError | Pesan sesuai masalah dan tombol Coba lagi |
| Sukses dengan data | Kartu hasil filter dan pengurutan |
| Sukses tetapi hasil kosong | Jumlah nol dan penjelasan/resets |

Penggantian Future dilakukan secara sinkron di `setState` setelah request baru dibuat. Request ditunggu di luar `setState` agar callback tidak mengembalikan Future. Retry dan RefreshIndicator menggunakan proses yang sama.

```dart
final request = _service.fetchCafes();
setState(() {
  _cafes = request;
});
try {
  final cafes = await request;
  if (!mounted || _cafes != request) return;
  if (_area != null && !cafes.any((cafe) => cafe.area == _area)) {
    setState(() => _area = null);
  }
} catch (_) {
  /* Error ditampilkan oleh FutureBuilder. */
}
```

## Pemrosesan di perangkat

Jumlah wilayah pada Jelajahi mengikuti jumlah nilai `area` unik yang tidak kosong. Jika wilayah yang dipilih hilang setelah pemuatan ulang, `_reload` menghapus filter wilayah tersebut. Hanya hasil dari permintaan terbaru yang boleh mengubah filter.

`filterCafes` menggabungkan pencarian tanpa membedakan huruf besar/kecil dengan filter wilayah, rating 4+, teks 24 jam, dan daftar favorit jika tab Favorit aktif. Hasil diurutkan pada salinan daftar sehingga respons asli tidak berubah. Rating yang sama diurutkan lagi menurut jumlah ulasan lalu ID agar hasil konsisten.

Favorit menyimpan daftar ID melalui SharedPreferences. Tampilan diperbarui setelah penyimpanan berhasil. `ListenableBuilder` mendengarkan perubahan untuk menyamakan ikon di kartu dan detail. Kegagalan penyimpanan diberi pesan; data lengkap kafe tetap dimuat dari jaringan.

## Peta dan batasan

Tombol peta membuka URL HTTPS Google Maps dari model. Jika URL tidak valid, model dapat membuat URL pencarian berdasarkan koordinat. Jika aplikasi peta gagal dibuka, Snackbar menawarkan penyalinan tautan. Data jam tidak dihitung sebagai status buka sekarang karena API hanya menyediakan teks dan tidak menyediakan jadwal terstruktur.

## Pengembangan lanjutan

Aplikasi menyediakan GUI, pengambilan HTTP asinkron, konversi JSON melalui model, tampilan data API, serta penanganan loading/sukses/error menggunakan FutureBuilder. Hasil pengujian tersedia di [PENGUJIAN.md](PENGUJIAN.md). Pengembangan selanjutnya dapat menambahkan cache offline, sinkronisasi favorit, foto yang disediakan sumber, dan jadwal terstruktur untuk perhitungan status buka.
