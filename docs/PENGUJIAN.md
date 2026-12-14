# Hasil pengujian Titik Seduh UAS

Pemeriksaan terakhir dilakukan pada **14 Desember 2026** dengan Flutter **3.50.2 stable**, Dart **3.14.2**, dan aplikasi **1.1.1+3**. Pengujian mencakup Chromium, emulator Android API 34, dan ponsel Android 17 (API 37). Catatan 7 Desember memakai versi 1.1.0+2.

## Navigasi dari Jelajahi ke Rencana

Pada 14 Desember, Chromium menjalankan versi web pada ukuran 390 × 844 piksel dengan data asli. Terhitung **satu permintaan GET** ke API kafe dengan status HTTP 200 sepanjang enam langkah berikut.

| Langkah dan tindakan | Hasil yang diamati |
| --- | --- |
| 1. Buka [Jelajahi](screenshots/uas-08-web-jelajahi.png) | Aplikasi menampilkan 874 tempat dan tiga tab. |
| 2. Ketuk [Rencana](screenshots/uas-09-web-rencana-kosong.png) | Halaman Rencana ngopi yang kosong menawarkan **Pilih kafe**. |
| 3. Tekan **Pilih kafe** dan gunakan [lokasi uji](screenshots/uas-05-web-terdekat.png) | Jelajahi terbuka kembali. Urutan Terdekat menempatkan Breeze Bean Coffee di posisi pertama dengan jarak 268 m. |
| 4. Buka [Detail](screenshots/uas-10-web-detail.png) | Nama, jarak, dan tombol **Atur kunjungan** terlihat. Kategori “Kedai Kopi” tidak dipakai sebagai alamat. |
| 5. Buka [editor](screenshots/uas-11-web-editor.png) dan simpan jadwal pukul 17.48 WIB | Pengingat sistem nonaktif di web. Setelah jadwal disimpan, editor tertutup dan Detail terlihat kembali. |
| 6. Kembali dari Detail dan pilih [Rencana](screenshots/uas-06-web-rencana.png) | Satu kartu Breeze Bean Coffee memuat jadwal 14 Desember 2026 pukul 17.48 WIB, status tanpa pengingat, serta aksi ubah, hapus, dan peta. |

Setelah enam langkah tersebut, pengujian menyimulasikan HTTP 503 untuk permintaan berikutnya. Setelah halaman dimuat ulang, Jelajahi menampilkan kode kesalahan dan tombol **Coba lagi**. Rencana tetap menampilkan Breeze Bean Coffee, Surabaya Pusat, dan waktu yang sama. Formulir **Ubah jadwal** dapat dibuka dan disimpan kembali. Setelah simulasi dihentikan, pemuatan ulang pada lebar 1.100 piksel menerima HTTP 200 dan menampilkan daftar dalam tiga kolom.

[Pengujian widget](../test/uas_widget_test.dart) mengulangi alur ini memakai data terkendali dan layanan notifikasi tiruan. Pengujian juga memastikan status pengingat dan jumlah GET. Bukti pengiriman notifikasi pada emulator tercantum di bawah.

## Hasil otomatis terbaru

| Pemeriksaan pada repositori UAS | Hasil aktual |
| --- | --- |
| `flutter analyze` | No issues found |
| `flutter test` | Seluruh **60 pengujian lulus** |
| `dart run tool/check_api.dart` | HTTP dan parsing model berhasil: **874 kafe, lima wilayah** |

Jumlah kafe mengikuti keadaan API saat pemeriksaan dan dapat berubah. Pemeriksaan API menggunakan CafeService dan Cafe produksi, dengan keluaran:

```text
HTTP dan parsing model berhasil: 874 kafe, 5 wilayah.
```

| Kelompok test | Bukti yang diperiksa |
| --- | --- |
| Service API dan model | HTTP, UTF-8, parsing JSON, timeout, respons invalid, data opsional, serta URL peta |
| Lokasi dan pengurutan | Haversine dalam meter, koordinat invalid, antimeridian, filter gabungan, urutan tanpa lokasi, GPS mati/ditolak, dan timeout 20 detik |
| Favorit dan rencana | Persistensi, muat store baru, edit/hapus, waktu lampau, ID alarm stabil, kegagalan tulis/alarm, pemulihan, serta operasi bersamaan |
| Batas plugin notifikasi | Instant UTC, ID, payload, mode inexact, dan pembatalan melalui kanal platform yang dikendalikan test |
| Widget UTS dan UAS | Loading/error/kosong, retry, pencarian tanpa GET tambahan, navigasi/favorit, GPS atas tindakan pengguna, rencana saat API gagal, editor, serta pembukaan Rencana dari event notifikasi |
| Layout | Lebar 320 dan 1100 px; teks 2× pada daftar/detail serta Rencana/editor |

Sumber test tersedia di [test/](../test/). Fake dan MockClient mengendalikan batas jaringan, penyimpanan, GPS, dan plugin agar kegagalan dapat direproduksi. Pengujian batas plugin memakai kanal tiruan; bukti pengiriman notifikasi Android dicatat terpisah di bawah.

## Pemeriksaan setelah perbaikan 14 Desember

| Kondisi uji | Hasil yang diamati |
| --- | --- |
| Alamat sama dengan kategori, termasuk saat kapitalisasi berbeda | Kategori tetap bisa dicari. Detail menampilkan “Alamat belum tersedia” dan kartu rencana baru memakai wilayah. |
| Wilayah Timur hilang setelah pemuatan ulang | Ringkasan berubah dari dua wilayah menjadi satu. Filter Timur dihapus dan ketiga kafe dari respons kedua terlihat. |
| Penyimpanan gagal saat menghapus Favorit | ID yang sebelumnya disimpan tetap terbaca setelah daftar dimuat ulang. |
| Simpan waktu awal dari formulir | Detik dan pecahan detik bernilai nol sehingga jadwal sesuai menit pada formulir. |
| Pindah dari Favorit ke Rencana saat HTTP 503 | Pengingat pada layanan tiruan dapat diaktifkan. Setelah data dibaca ulang, satu jadwal dengan waktu yang sama dan pengingat aktif tetap ada. |

## Build dan pemeriksaan runtime

| Target terbaru | Status | Bukti |
| --- | --- | --- |
| Android debug | Lulus | 7 Desember, APK terpasang di emulator setelah perbaikan Escape. |
| Android release | Lulus | 14 Desember, APK 1.1.1+3 berhasil dibangun dan dipasang di emulator serta ponsel fisik. |
| Flutter Web | Lulus | 14 Desember, build berhasil dan alur enam langkah di atas diperiksa di Chromium. |

Pada 7 Desember, unduhan mesin Flutter dari Google Storage sempat terhambat. Artefak resmi Flutter yang sudah tersimpan disajikan melalui server lokal sementara untuk mengisi cache Gradle. Pada 14 Desember, Gradle memakai salinan lokal artefak mesin Flutter yang sudah diverifikasi dari cache dalam mode luring. Petunjuk untuk menjalankan aplikasi di perangkat lain memakai sumber unduhan bawaan Flutter.

### APK rilis di ponsel fisik pada 14 Desember 2026

Android 17 menerima pembaruan dari 1.1.0+2 ke 1.1.1+3. Waktu instalasi awal tetap sama. Hasil SHA-256 APK yang terpasang cocok dengan berkas rilis lokal. Aplikasi terbuka dengan status `OK` dan memuat 874 tempat dari lima wilayah.

Pada versi 1.1.0+2, posisi perangkat berhasil diperoleh dan urutan Terdekat aktif. Pada satu percobaan versi 1.1.1+3, lokasi belum diperoleh dalam 20 detik. Aplikasi menampilkan pesan untuk mencoba lagi dan kotak pencarian tetap tersedia. Pengujian juga menemukan alarm kunjungan di Android. Pengiriman notifikasi dan ketukan pada notifikasi diperiksa di emulator.

### APK rilis di emulator API 34 pada 14 Desember 2026

| Tindakan | Hasil |
| --- | --- |
| Menggunakan [posisi uji di Surabaya](screenshots/uas-01-terdekat-android.png) | Breeze Bean Coffee tampil pertama pada jarak 269 m. Detail menandai alamat sebagai belum tersedia. |
| Menyimpan [kunjungan pukul 17.10](screenshots/uas-02-editor-android.png) | [Kartu Rencana](screenshots/uas-03-rencana-android.png) menampilkan Surabaya Pusat dan status Pengingat terjadwal. Android mencatat waktu alarm pukul 17.10.00,000 WIB. |
| Menekan Home | Log Android mencatat notifikasi ID 2 pada pukul 17.11.13 WIB. [Panel notifikasi](screenshots/uas-04-notifikasi-android.png) menampilkan nama kafe dan teks “Rencana ngopimu sudah tiba.” |
| Mengetuk notifikasi | [Rencana](screenshots/uas-12-notifikasi-dibuka-android.png) terbuka pada pukul 17.12 WIB. Kunjungan 17.10 ditandai sudah berlalu. |

### Pengujian sebelumnya pada 7 Desember 2026

Pemeriksaan Android pada 7 Desember dilakukan pada emulator **API 34**, menggunakan APK debug dan release. Pemasangan APK hasil build ulang mempertahankan rencana yang disimpan sebelumnya.

| Tindakan runtime yang telah dilakukan | Hasil yang diamati |
| --- | --- |
| Membuka aplikasi dengan API asli | Daftar memuat 874 kafe |
| Menolak izin lokasi | Daftar dan pencarian biasa tetap dapat digunakan |
| Mengizinkan lokasi saat aplikasi digunakan | Posisi uji lintang -7.2756, bujur 112.7378 menghasilkan Breeze Bean Coffee dengan jarak garis lurus 269 m |
| Membuka editor, memilih waktu 05.35 WIB, dan menyimpan pengingat | Rencana tersimpan; `dumpsys alarm` menunjukkan alarm Android terdaftar |
| Membawa aplikasi ke latar belakang melalui HOME | Pengingat tampil sekitar 05.35.50 WIB, sekitar 50 detik setelah jadwal; `dumpsys notification` memuat NotificationRecord paket `com.example.uts`, ID 1, kanal `kunjungan_kafe` |
| Membuka panel notifikasi | Judul aktual: “Waktunya singgah di Breeze Bean Coffee”, isi: “Kedai Kopi”, sesuai data sebelum perbaikan alamat pada versi 1.1.1 |

Waktu pengiriman adalah hasil pengamatan satu emulator. Android memakai `inexactAllowWhileIdle`; penundaan sistem tetap mungkin terjadi. Angka di atas tidak menjadi jaminan ketepatan waktu pada perangkat lain.

### Interaksi di emulator dan Chromium pada 7 Desember 2026

Tabel berikut mencatat hasil tindakan pada runtime. Pemeriksaan keyboard terakhir menggunakan bundle web setelah perbaikan Escape.

| Pemeriksaan lanjutan | Hasil pengamatan |
| --- | --- |
| Mengetuk notifikasi | PASS: membuka Rencana; kunjungan 05.35 ditandai sudah berlalu |
| Memasang APK debug baru | PASS: aplikasi terbuka dan rencana 05.35 tetap ada |
| Restart tanpa Wi-Fi | PASS: setelah force-stop dan dibuka ulang, snapshot rencana 06.38 tetap terbaca; alarm mendatang dipasang ulang |
| Ubah dan hapus rencana | PASS: jadwal menjadi 06.38 dengan ID 1; Batal mempertahankan rencana, Hapus mengosongkan daftar dan membatalkan alarm aktif |
| Kontrol daftar dan detail | PASS: pencarian Kollabora, hapus pencarian, wilayah Barat, Rating 4+, 24 jam, Nama A–Z, Favorit, peta Google Maps, serta dialog Tentang bekerja di browser; filter tidak menambah GET |
| Runtime web | PASS: Chromium memuat 874 kafe; GPS memilih urutan Terdekat dengan satu GET. Buat/reload/edit ke 8 Desember/hapus rencana bekerja; API 503 yang disengaja tetap memungkinkan membaca rencana; editor/daftar muat pada 320 px dan layar lebar |
| Keyboard pada bundle akhir | PASS: Tab/Shift+Tab berpindah antara input/tombol, Enter membuka Tentang dan editor, Space mengaktifkan navigasi/hapus pencarian, Escape menutup dialog dan editor yang tidak sibuk; fokus mengikuti kontrol aktif |

Pengingat web dinonaktifkan dengan penjelasan batasan platform. Batal pada konfirmasi hapus mempertahankan rencana; Hapus menghilangkannya dari penyimpanan. Console dan page error kosong pada alur normal; error HTTP 503 hanya muncul pada skenario kegagalan yang sengaja disuntikkan.

Pemeriksaan keyboard menemukan `isDismissible: false` menonaktifkan Escape pada editor. Setelah memakai perilaku penutupan bawaan Material, test regresi Escape berubah dari gagal menjadi lulus. Test penyimpanan tertunda membuktikan Escape, sentuhan di luar sheet, dan tombol kembali tetap diblokir oleh PopScope saat proses simpan berlangsung. Pemeriksaan format terbaru mencakup 31 berkas Dart tanpa perubahan tersisa.

## Dasar UTS dan regresi release terdahulu

UTS mempunyai **29 test lulus** pada Flutter 3.47.7 / Dart 3.13.5, dengan catatan pemeriksaan 23 Oktober 2026. Sebelum pengembangan UAS, 29 test tersebut kembali lulus pada SDK yang dipakai untuk UAS. Fitur pencarian, filter, detail, Favorit, dan peta menjadi dasar yang dipertahankan.

Pada pemeriksaan release UTS, `shared_preferences_android` 2.5.0 mengalami `NoSuchMethodError` saat startup. Pembaruan ke **2.5.3**, yang menyertakan aturan R8 resmi, memperbaiki masalah tersebut. APK release UTS kemudian memuat 874 kafe, membuka Google Maps, dan mempertahankan Favorit setelah aplikasi dibuka ulang. Lockfile UAS tetap memakai 2.5.3. Lihat [changelog plugin](https://pub.dev/packages/shared_preferences_android/changelog). Hasil historis ini dibedakan dari build dan runtime UAS terbaru pada tabel di atas.

## Mengulangi pemeriksaan

Jalankan dari direktori repositori UAS dengan Flutter, Android SDK, emulator API 34, serta koneksi internet yang tersedia:

```bash
flutter --version
flutter pub get
flutter analyze
flutter test
dart run tool/check_api.dart
flutter build apk --debug
flutter build apk --release
flutter build web --no-web-resources-cdn
```

Untuk emulator Android, gunakan perangkat uji yang ditampilkan oleh `adb devices`. Langkah pemasangan di ponsel fisik tersedia di [README](../README.md#build-dan-pengujian).

```bash
adb install -r build/app/outputs/flutter-apk/app-debug.apk
adb shell am start -n com.example.uts/.MainActivity
adb emu geo fix 112.7378 -7.2756
adb shell dumpsys alarm
adb shell dumpsys notification --noredact
```

Urutan `geo fix` adalah bujur lalu lintang. Buka Gunakan lokasi saya dan izinkan lokasi untuk menguji hasil GPS; ulangi setelah penolakan izin untuk memeriksa alur kegagalan. Buat rencana beberapa menit mendatang, izinkan pengingat, tekan HOME, lalu periksa panel notifikasi. Ketuk notifikasi, buka ulang aplikasi, ubah jadwal, dan hapus rencana dengan konfirmasi. Catat keadaan aplikasi dan alarm setelah setiap tindakan.

Untuk menjalankan web hasil build pada localhost:

```bash
python3 -m http.server 8765 --bind 127.0.0.1 --directory build/web
```

Buka `http://127.0.0.1:8765`, periksa console, lalu jalankan pencarian, filter, detail, Favorit, dan rencana. Muat ulang untuk memeriksa persistensi browser. Web dapat meminta lokasi pada localhost/HTTPS dan menyimpan rencana, tetapi menjelaskan bahwa pengingat sistem terjadwal tidak tersedia.

## Delivery Gate antislop

Mode **DURING** mengikuti pilihan pengguna. Arah tampilan dan navigasi telah disetujui dalam [rancangan UAS](superpowers/specs/2026-12-06-pengembangan-uas-design.md): identitas krem/cokelat/terakota UTS, ilustrasi kopi yang sudah ada, **ENERGY 1 / RHYTHM 2 / MOTION 1**. Tidak ada aset visual baru yang dibuat untuk UAS.

Gate keseluruhan **PASS**. Setiap baris menyebut bukti source, test, atau runtime yang digunakan. Kontrol Flutter dinilai melalui widget Material dan semantics; ketentuan elemen HTML diterapkan pada shell web bila sesuai.

### R-01 sampai R-40

| Aturan | Status | Bukti dan tujuan |
| --- | --- | --- |
| R-01, warna/gradien | PASS | [Tema](../lib/theme/app_theme.dart) memakai palet kopi UTS untuk identitas dan hierarki; tidak memakai gradien atau glow. |
| R-02, copy | PASS | Pencarian karakter em dash pada `lib/` dan `web/` tidak menemukan teks UI tersebut. |
| R-03, responsif | PASS | [Widget UTS](../test/widget_test.dart) memeriksa 320/1100 px; [widget UAS](../test/uas_widget_test.dart) memeriksa Rencana/editor 320 px dan teks 2× tanpa exception layout. Kontrol menggunakan target sentuh bawaan Material. |
| R-04, ikon | PASS | Ikon lokasi, kalender, peta, dan bookmark menerangkan fungsi; bintang pada [CafeCard](../lib/widgets/cafe_card.dart) menandai rating API. |
| R-05, susunan halaman | PASS | [Home](../lib/screens/home_screen.dart) berisi pencarian/filter/hasil, [Detail](../lib/screens/cafe_detail_screen.dart) berisi informasi satu kafe, dan [Rencana](../lib/screens/visit_screen.dart) berisi jadwal; setiap susunan mengikuti isi. |
| R-06, tipografi | PASS | [Tema](../lib/theme/app_theme.dart) memakai font sistem UTS dengan ukuran judul/isi berbeda. Label kapital singkat di Home berfungsi sebagai identitas bagian; tidak ada font monospace pada UI. |
| R-07, latar | PASS | [CoffeePattern](../lib/widgets/coffee_art.dart) menggambar biji kopi berkontras rendah pada area ilustrasi, menghubungkan latar dengan domain aplikasi. |
| R-08, panah tombol | PASS | Tindakan memakai label dan ikon fungsional pada [peta](../lib/widgets/map_button.dart) serta [editor](../lib/widgets/visit_editor.dart); tidak ada panah dekoratif berulang. |
| R-09, badge | PASS | Chip Home adalah filter interaktif; label verifikasi pada Detail mengikuti sumber API. Tidak ada badge promosi. |
| R-10, glassmorphism | PASS | Home, kartu, dan editor menggunakan Material/latar solid; source tidak menambahkan blur kaca. |
| R-11, radius | PASS | [Tema](../lib/theme/app_theme.dart), [CafeCard](../lib/widgets/cafe_card.dart), dan [Rencana](../lib/screens/visit_screen.dart) membedakan radius input 16, kartu 15/18, dan tombol 28. |
| R-12, bayangan | PASS | Kartu memakai garis pembatas pada source; elevasi dialog/sheet memakai perilaku Material untuk menunjukkan lapisan interaksi. |
| R-13, glow | PASS | Source tema, screen, dan widget tidak menambahkan efek glow. |
| R-14, kartu | PASS | CafeCard mengulang format nama/wilayah/rating agar tempat mudah dibandingkan; kartu Rencana menekankan waktu/status. Tujuan konsistensi berasal dari isi direktori dan jadwal. |
| R-15, CTA | PASS | Label aktual: Gunakan lokasi saya, Atur kunjungan, Simpan rencana, Ubah jadwal, dan Buka peta. |
| R-16, buzzword | PASS | Teks source menjelaskan pencarian, jarak, dan kunjungan; pemeriksaan `lib/` tidak menemukan slogan AI/marketing generik. |
| R-17, angka | PASS | Jumlah berasal dari respons CafeService, rating/ulasan dari model, dan jarak dari Haversine; pemeriksaan API aktual menghasilkan 874 kafe/lima wilayah. |
| R-18, testimoni | PASS | Source tidak menyediakan testimoni, avatar pelanggan, atau identitas pengguna fiktif. |
| R-19, animasi | PASS | Tidak ada controller animasi dekoratif; transisi Material mempertahankan MOTION 1. Ilustrasi CustomPainter bersifat statis. |
| R-20, identitas | PASS | Gerobak, cangkir, pola biji kopi, warna kopi, dan istilah Rencana Ngopi membentuk identitas khusus panduan kafe Surabaya. |
| R-21, mode gelap | PASS | [App](../lib/app.dart) menyediakan satu tema terang sesuai rancangan, tanpa toggle tema. |
| R-22, ilustrasi | PASS | [CoffeeArt](../lib/widgets/coffee_art.dart) adalah ilustrasi kopi UTS yang diteruskan sesuai rancangan, bukan foto kafe. |
| R-23, persetujuan/aset | PASS | [Rancangan](superpowers/specs/2026-12-06-pengembangan-uas-design.md) mencatat persetujuan navigasi Jelajahi/Favorit/Rencana dan penerusan aset UTS. |
| R-24, navigasi | PASS | NavigationBar Home mempunyai tiga tujuan nyata; test membuka Detail, Favorit, dan Rencana, termasuk route dari event notifikasi. |
| R-25, kontras | PASS | Perhitungan luminansi warna tema: ink/krem 11,20:1; muted/krem 5,62:1; muted/peach 4,75:1; putih/terakota 6,18:1. Pasangan teks informatif eksplisit tersebut memenuhi AA; tulisan pada ilustrasi merupakan bagian dekoratif yang dikecualikan dari semantics. |
| R-26, kontrol berfungsi | PASS | Pencarian/filter/sort, tiga tab, Detail, peta, Tentang, GPS, editor, simpan/edit/hapus, Batal, dan pengingat diperiksa melalui daftar tindakan runtime di atas serta widget test. |
| R-27, keadaan UI | PASS | [StateMessage](../lib/widgets/state_message.dart), FutureBuilder Home, status GPS, dan error/sibuk editor menangani kosong/loading/gagal; test memeriksa API error, retry, kosong, serta rencana saat API gagal. |
| R-28, FAQ | PASS | Tidak ada bagian FAQ pada aplikasi. |
| R-29, palet | PASS | Krem/cokelat dan aksen terakota menjadi warna utama; peach/tan mendukung ilustrasi, putih dan garis netral memisahkan konten pada [tema](../lib/theme/app_theme.dart). |
| R-30, orisinalitas | PASS | Rancangan meneruskan identitas Titik Seduh UTS; source memakai direktori kafe dan ilustrasi kopi sendiri tanpa pola produk populer yang ditiru. |
| R-31, alasan keputusan | PASS | [Rancangan](superpowers/specs/2026-12-06-pengembangan-uas-design.md) mencatat alasan warna, font sistem, urutan jadwal, ikon, dan transisi Material. |
| R-32, keyboard/fokus | PASS | Chromium: Tab/Shift+Tab berpindah antara input/tombol, Enter/Space mengaktifkan kontrol, Escape menutup Tentang/editor; border fokus input dan kontrol aktif diperiksa. Penutupan saat simpan ditolak pada test regresi. |
| R-33, implementasi langsung | PASS | Fitur ditulis langsung pada source `lib/`; ilustrasi lokal pada [CoffeeArt](../lib/widgets/coffee_art.dart) dan widget Material membentuk UI aplikasi. |
| R-34, tema yang dikirim | PASS | Satu AppTheme.light dipakai oleh MaterialApp dan suite layout; tidak ada mode kedua yang belum disiapkan. |
| R-35, verifikasi penyerahan | PASS | Analyze bersih, 60 pengujian lulus, API asli, build debug/release/web, dan daftar tindakan Android/Chromium di atas berhasil. Console alur normal tidak berisi error; notifikasi Android diterima ketika aplikasi di latar belakang. |
| R-36, klaim | PASS | Dokumen membedakan hasil terukur, batasan platform, dan pemeriksaan yang menunggu; tidak ada klaim keamanan, sertifikasi, pelanggan, atau performa buatan pada UI. |
| R-37, arah desain | PASS | Persetujuan dan arah krem/cokelat UTS beserta ketiga dial tercatat dalam rancangan sebelum implementasi. |
| R-38, konten nyata | PASS | Informasi kafe memakai API; [model](../lib/models/cafe.dart) mempertahankan data opsional yang kosong, dan ilustrasi disebut dekoratif. Data fake terbatas pada test. |
| R-39, semantics/affordance | PASS | Tombol Material berlabel/tooltip, field berlabel, error liveRegion, ilustrasi ExcludeSemantics. Pohon aksesibilitas browser mengenali tombol/input/tab dan fokus keyboard bekerja. Shell memakai `lang="id"`, title, script async, tanpa pembatasan zoom; tag HTML kontrol/landmark tidak langsung berlaku pada widget Flutter. |
| R-40, mekanisme performa | PASS | CoffeeArt/CoffeeCartArt memakai SizedBox berdimensi; ilustrasi dibuat lokal tanpa unduhan hero. Shell memuat bootstrap async dan tidak menambahkan script pihak ketiga yang memblokir render. `img`/video/iframe/fetchpriority tidak berlaku pada ilustrasi canvas. Lighthouse/Core Web Vitals **tidak diukur**. |

### Liveliness

| Pemeriksaan | Status | Bukti |
| --- | --- | --- |
| Dial eksplisit | PASS | ENERGY 1 / RHYTHM 2 / MOTION 1 tercatat dalam rancangan. |
| Konsisten dengan dial | PASS | Warna hangat tenang, susunan berbeda untuk daftar/detail/jadwal, dan ilustrasi statis dengan transisi Material. |
| Fokus tiap layar | PASS | Home menekankan pencarian/hasil; Detail menekankan nama dan tindakan kunjungan; Rencana menekankan jadwal/status. Struktur terlihat pada source masing-masing screen. |
| Ruang sebagai struktur | PASS | Padding bagian, jarak judul/isi, Divider kartu, dan Wrap kontrol pada source memisahkan tugas serta mengakomodasi layar sempit. |
| Aksen disengaja | PASS | Terakota menonjolkan tindakan/status penting, dengan latar krem dan teks cokelat. |
| Motif identitas | PASS | Cangkir, gerobak, dan pola biji kopi di CoffeeArt diteruskan dari UTS. |
| Design Read sebelum implementasi | PASS | Rancangan yang disetujui menjelaskan identitas, tiga dial, dan alasan tata letak sebelum pengembangan. |

### Craftsmanship C-1 sampai C-5

| Prinsip | Status | Bukti |
| --- | --- | --- |
| C-1, keputusan bertujuan | PASS | Alasan warna, font, ikon, dan daftar jadwal tercatat pada rancangan dan aturan R-01/R-04/R-06/R-14/R-31. |
| C-2, fungsi lengkap | PASS | Alur dan kontrol pada R-26/R-35 mempunyai hasil runtime yang dicatat; penutupan keyboard diperbaiki dan diuji regresi. |
| C-3, isi menentukan susunan | PASS | Bagian aplikasi berasal dari pencarian kafe, informasi kafe, Favorit, dan rencana kunjungan; tidak ada bagian marketing pengisi. |
| C-4, ketahanan | PASS | Test kosong/loading/error, API gagal, 320/1100 px, dan teks 2× lulus; runtime offline, keyboard, persistensi, serta kegagalan API diperiksa. |
| C-5, bukti klaim | PASS | Hasil API, 60 pengujian, status build, serta waktu notifikasi dipisahkan menurut bukti; fake diberi lingkup test dan tidak disajikan sebagai data produksi. |

## Batas pemeriksaan

Aplikasi diuji di emulator Android API 34, ponsel Android API 37, dan Chromium. Pengujian iOS, macOS, dan Windows belum dilakukan. Konfigurasi iOS disiapkan pada source. Pengingat browser terjadwal tidak diimplementasikan.

Jarak merupakan garis lurus menuju dataset kafe Surabaya. Favorit/rencana hanya tersimpan pada perangkat atau browser yang sama. Pemeriksaan source dan widget membantu menilai keterbacaan serta semantics, tetapi tidak menjadi audit aksesibilitas menyeluruh. Tidak ada pengukuran performa lapangan, audit backend API, atau jaminan kebenaran isi data penyedia API.
