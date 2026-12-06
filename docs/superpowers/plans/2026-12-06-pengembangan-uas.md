# Rencana implementasi Titik Seduh UAS

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox syntax for tracking.

**Goal:** Menambahkan lokasi dinamis, Rencana Ngopi, notifikasi lokal, dan laporan perubahan UTS ke UAS.

**Architecture:** Pertahankan model/service/screen Flutter yang ada. Koordinat divalidasi di model, pengurutan di CafeQuery, rencana di VisitStore, dan alarm/izin di NotificationService. Screen rencana memakai data lokal tanpa bergantung pada request API.

**Tech Stack:** Flutter 3.50.2, Dart 3.14.2, http, shared_preferences, url_launcher, geolocator, flutter_local_notifications, timezone, material_ui.

**Spec:** ../specs/2026-12-06-pengembangan-uas-design.md

Task 1–3 dan build/API di bawah telah dibuktikan pada sesi pengembangan 6 Desember 2026: 54 test lulus, analisis tanpa isu, serta build Android dan web berhasil. Status tersebut mencatat bukti sesi sebelumnya; hasil pemeriksaan akhir pada repositori UAS dicatat dalam [PENGUJIAN.md](../../PENGUJIAN.md).

## Global Constraints

- Jelajahi | Favorit | Rencana; tema krem/cokelat UTS, ENERGY 1 / RHYTHM 2 / MOTION 1.
- Satu posisi diambil atas tindakan pengguna; satu rencana per kafe; waktu lampau ditolak.
- Jarak garis lurus, data hanya kafe Surabaya; filter tidak mengulang GET.
- Notifikasi hanya Android/iOS yang didukung, inexactAllowWhileIdle di Android, tanpa exact alarm atau background location.
- PDF UTS asli dipertahankan lokal; laporan UAS melanjutkannya dengan tambahan fitur dan hasil yang sudah teruji.
- Lanjutkan penyerahan pada repositori terpisah `ikwfahmi/titik-seduh-uas` dan checkout `titik-seduh-uas`. Sesuai instruksi terbaru pengguna, PDF UTS/UAS, sumber laporan, dan pembangun PDF tetap lokal tanpa diunggah ke GitHub. Repositori memuat source aplikasi, dokumentasi teknis, screenshot, serta bukti runtime; commit/push dilakukan untuk repositori UAS setelah verifikasi selesai.

## Review Focus

- Izin ditolak/GPS mati: pencarian biasa tetap bekerja, tidak ada lokasi palsu (Task 1/3).
- Koordinat tidak valid/kafe tanpa lokasi: jarak kosong dan urutan terakhir (Task 1).
- Penyimpanan gagal sesudah alarm dibatalkan: rencana lama tetap ada dan alarm dipulihkan (Task 2).
- Jadwal diubah, dihapus, aplikasi dibuka ulang: tidak ada alarm lama ganda atau jadwal lampau baru (Task 2/4).
- API gagal, browser, teks 2x di 320 px: halaman rencana tetap terbaca tanpa janji notifikasi palsu (Task 3/4).

## Task 1: Lokasi dan jarak

**Files:** models/coordinates.dart, models/cafe.dart, models/cafe_query.dart, services/location_service.dart, pubspec.yaml, test/location_test.dart.

**Interfaces:** `Coordinates(double latitude, double longitude)`, `Cafe.coordinates`, `Cafe.distanceFrom(Coordinates origin)`, `CafeSort.distance`, `filterCafes(..., Coordinates? origin)`, `LocationService.locate(): Future<Coordinates>`.

- [x] Tambah dependency yang sesuai SDK dan konfigurasi izin native.
- [x] Tambah test jarak satu derajat lintang sekitar 111.195 km, koordinat invalid, urutan terdekat/tanpa koordinat/filter gabungan.
- [x] Implementasikan model dan pengurutan menggunakan Haversine pada `dart:math`. Geolocator menangani pengambilan GPS; service menerjemahkan kegagalan izin/GPS/timeout.
- [x] Verifikasi test lokasi, pengurutan, dan service API lulus dalam seluruh suite.

## Task 2: Persistensi dan alarm kunjungan

**Files:** models/visit_plan.dart, services/notification_service.dart, services/visit_store.dart, test/visit_store_test.dart, test/notification_service_test.dart, manifest/Gradle/iOS.

**Interfaces:** `VisitPlan(cafe, scheduledAt, notificationId, remind)`, `VisitStore.load(notifications:)`, `save(cafe, scheduledAt, remind:)`, `remove(plan)`, `refreshNotifications()`, `NotificationService.schedule(plan)`, `cancel(id)`, `pendingIds()`, `requestPermission()`.

- [x] Tambah test simpan/restart/ubah/hapus, waktu lampau, izin ditolak, ID notifikasi, persistensi gagal, dan alarm gagal.
- [x] Simpan snapshot minimum kafe dan UTC instant; tampilkan lokal. Cegah operasi bersamaan. Batalkan alarm lama sebelum menyimpan perubahan; pulihkan jika persistensi gagal. Jika penjadwalan baru gagal, rencana tetap ada dengan status jujur dan bisa dicoba lagi.
- [x] Inisialisasi notifikasi tanpa meminta izin startup. Jadwalkan instant UTC lewat TZDateTime, bukan zona hardcode. Periksa izin dan pending alarm untuk status aktual; jangan otomatis menjadwal ulang rencana yang sudah lewat.
- [x] Verifikasi test store/service lulus dalam seluruh suite.

## Task 3: Integrasi UI

**Files:** app.dart, main.dart, home_screen.dart, cafe_detail_screen.dart, visit_screen.dart, widgets/visit_editor.dart, widgets/cafe_card.dart, theme/app_theme.dart, widget tests.

**Interfaces:** App/Home menerima VisitStore dan LocationService; Detail menerima VisitStore dan origin. `showVisitEditor(context, cafe:, visits:)` dipakai Detail dan Rencana.

- [x] Tambah widget test lokasi sukses/gagal tanpa GET tambahan, rencana kosong/offline, detail ke editor, perubahan jadwal, dan layar sempit/teks besar.
- [x] Tambah kontrol lokasi, pengurutan dinamis, jarak, navigasi Rencana, form tanggal/waktu/notifikasi, konfirmasi hapus, dan aksi peta. Semua aksi mempunyai feedback dan keadaan sibuk.
- [x] Gunakan material_ui pengganti impor deprecated pada SDK saat ini, lokalisasi Indonesia untuk pemilih tanggal/waktu, dan warna teks/tombol yang memenuhi kontras.
- [x] Jalankan seluruh `flutter test` dan `flutter analyze`; 54 test lulus dan analisis tanpa isu.

## Task 4: Runtime dan laporan

**Files di repositori:** README.md, docs/PENGUJIAN.md, docs/IMPLEMENTASI.md, docs/screenshots/uas-*.png. Laporan UAS, sumber laporan, dan pembangun PDF disimpan lokal.

- [x] Build APK debug/release dan web; jalankan service produksi pada API asli, menerima 874 kafe dari lima wilayah pada sesi 6 Desember 2026.
- [x] Jalankan emulator Android, masukkan GPS Surabaya, lakukan alur terdekat, buat/ubah/hapus rencana, restart, dan notifikasi terjadwal saat app di latar belakang. Simpan screenshot asli beserta keterbatasan.
- [x] Susun laporan UAS lokal sebagai kelanjutan laporan UTS, dengan cover UAS, tabel perbandingan, implementasi tambahan, screenshot, uji, batasan, dan referensi primer. Simpan PDF, sumber laporan, dan pembangunnya lokal tanpa mengunggahnya ke GitHub.
- [x] Review independen seluruh diff; perbaiki temuan material dan jalankan bukti yang relevan. Pemeriksaan browser menemukan masalah Escape; perbaikan dan dua test regresi telah diperiksa kembali.
- [x] Verifikasi PDF dapat dibaca dan judul/bagian/screenshot tercakup. Catat Delivery Gate antislop dengan bukti dalam dokumen pengujian. Selesai setelah syarat desain terpenuhi.

Pemeriksaan akhir 7 Desember 2026 pada repositori UAS: 56 test lulus, analisis bersih, build debug/release/web berhasil. Android membuktikan GPS, persistensi offline, pemulihan/pembatalan alarm, dan notifikasi di latar belakang. Chromium membuktikan alur rencana serta keyboard. Bukti dan batasan dicatat pada dokumen pengujian.
