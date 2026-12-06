# Pengembangan UAS Titik Seduh

Status: disetujui pengguna pada 6 Desember 2026 untuk dilanjutkan ke implementasi.

## Tujuan dan dasar UTS

Melanjutkan aplikasi UTS agar memenuhi arahan UAS: mempertahankan data dinamis, menambah sedikitnya satu halaman, informasi baru, fitur, notifikasi, dan penjelasan perubahan pada laporan. Dasar pembanding adalah `240605110116_UTS_Pemrograman Mobile_Titik Seduh.pdf`, bukan asumsi bahwa aplikasi hanya memiliki satu halaman.

Saat diperiksa, aplikasi sudah mempunyai Jelajahi, Favorit, Detail, data HTTP dari Surabaya Cafe API, pencarian/filter/pengurutan lokal, penyimpanan favorit, dan Google Maps. Seluruh 29 pengujian awal lulus pada Flutter 3.50.2 / Dart 3.14.2. Pemeriksaan service terhadap API asli berhasil memetakan 874 kafe dan lima wilayah. Analisis awal menemukan 10 informasi deprecation impor Material pada SDK baru, yang perlu ditangani saat implementasi. Future daftar kafe dibuat di initState dan hanya diganti saat pemuatan ulang.

## Pilihan pendekatan

1. **Lokasi terdekat dan Rencana Ngopi, direkomendasikan.** Memakai koordinat kafe yang sudah tersedia; menambah manfaat lokasi serta jadwal kunjungan dengan notifikasi yang berhubungan langsung dengan aplikasi.
2. **Cuaca sekitar kafe.** Berguna untuk memilih tempat, tetapi memerlukan sumber API cuaca tambahan dan tetap membutuhkan fitur lain untuk notifikasi kunjungan.
3. **Halaman informasi kopi statis.** Lebih kecil, tetapi kurang menunjukkan perkembangan data dinamis dan tidak memenuhi tambahan notifikasi.

Pengguna menyetujui pilihan pertama. Tetap menggunakan Flutter, struktur model/service/screen yang tersedia, serta backend kafe yang sama. Android menjadi target verifikasi utama sesuai laporan UTS. Web tetap dapat membuka daftar dan menyimpan rencana; pengingat sistem hanya diaktifkan pada platform yang benar-benar mendukungnya.

## Perilaku yang ditambahkan

### Lokasi dan jarak

- Tombol **Gunakan lokasi saya** meminta izin ketika diketuk, lalu mengambil satu posisi perangkat. Tidak ada pelacakan di latar belakang.
- Kartu dan detail menampilkan perkiraan jarak garis lurus dari posisi tersebut. Informasi ini bukan jarak rute atau waktu perjalanan.
- Pilihan pengurutan **Terdekat** tersedia setelah posisi berhasil diperoleh. Filter wilayah/rating/24 jam, pencarian, dan Favorit tetap dapat digabungkan.
- Koordinat sumber maupun perangkat harus valid dan terbatas pada rentang lintang/bujur. Kafe tanpa koordinat valid tidak diberi jarak palsu dan ditempatkan terakhir saat diurutkan berdasarkan jarak.
- GPS mati, izin ditolak, penolakan permanen, timeout, dan platform tidak didukung mendapat pesan serta tindakan yang sesuai. Aplikasi tetap dapat digunakan tanpa izin lokasi. Data kafe tetap hanya meliputi Surabaya meskipun pengguna berada di kota lain.

### Halaman Rencana Ngopi dan notifikasi

- Navigasi bawah: **Jelajahi | Favorit | Rencana**. Detail tetap dibuka melalui Navigator.
- Dari Detail, tombol **Atur kunjungan** membuka pemilihan tanggal dan waktu mendatang. Satu kafe mempunyai paling banyak satu rencana aktif; mengatur ulang mengganti jadwal yang sama.
- Halaman Rencana menampilkan nama kafe, alamat, waktu kunjungan lokal, serta keadaan notifikasi. Pengguna dapat mengubah jadwal, membuka peta, dan menghapus rencana dengan konfirmasi.
- Rencana disimpan di perangkat menggunakan pola SharedPreferences yang sudah dipakai Favorit. Salinan minimum nama/alamat/tautan peta disimpan agar rencana tetap terbaca ketika API gagal atau tidak ada internet.
- Notifikasi lokal dijadwalkan pada waktu pilihan pengguna. Izin notifikasi diminta saat pengguna memilih pengingat, bukan saat startup. Menolak izin tidak menghapus rencana dan diberi keterangan bahwa notifikasi tidak aktif.
- Mengubah jadwal mengganti pengingat sebelumnya; menghapus rencana membatalkan pengingat. Waktu lampau ditolak. Rencana yang waktunya berlalu diberi status selesai, tidak dijadwalkan ulang menjadi pengingat baru.
- Identitas notifikasi stabil dan valid untuk platform. Operasi simpan/ubah/hapus dicegah berjalan bersamaan. Kegagalan penyimpanan atau penjadwalan tidak boleh dilaporkan sebagai berhasil; keadaan rencana dan pengingat harus dapat diperiksa kembali setelah aplikasi dibuka.
- Pada Android gunakan penjadwalan tanpa izin exact alarm; keterlambatan karena penghematan daya sistem dijelaskan pada informasi pengingat. Konfigurasi receiver memulihkan alarm yang masih terjadwal setelah reboot. Web menampilkan batasan bahwa notifikasi terjadwal tidak tersedia.

## Tampilan dan batasan

Pertahankan identitas krem, cokelat, terakota, dan ilustrasi kopi milik UTS. ENERGY 1 / RHYTHM 2 / MOTION 1: tenang, urutan informasi jelas, hanya transisi bawaan Material. Warna teks/tombol diperiksa untuk keterbacaan. Tipografi sistem mengikuti UTS agar tidak menambah unduhan font. Rencana memakai daftar berurutan waktu karena pengguna perlu melihat kunjungan berikutnya. Tombol memakai ikon lokasi, kalender, dan lonceng sesuai fungsi. Tidak membuat logo atau ilustrasi baru.

Tampilan harus menangani data kosong, proses berlangsung, kegagalan, layar 320 px, teks besar, dan penggunaan keyboard. Tidak menambahkan akun, pemesanan, perubahan server, sinkronisasi antarperangkat, tracking lokasi, atau API cuaca.

## Tanggung jawab kode

- Model dan helper memiliki validasi koordinat, penghitungan jarak, serta data rencana.
- CafeQuery memiliki pengurutan terdekat; daftar respons asli tidak berubah.
- Service lokasi menangani izin dan pengambilan GPS, menggunakan plugin platform.
- Store rencana menangani persistensi; service notifikasi menangani kemampuan platform, izin, dan alarm. Aturan kegagalan dan pemulihan harus eksplisit, bukan menyembunyikan error.
- Screen memakai service/store tersebut dan komponen yang sudah tersedia. Rencana tidak bergantung pada keberhasilan Future API.
- Pemilihan dependency kompatibel dan rincian implementasi ditetapkan pelaksana setelah membaca dokumentasi package. Tidak mengganti arsitektur keseluruhan.

## Laporan dan hasil akhir

Pertahankan PDF UTS asli secara lokal. Laporan UAS melanjutkan laporan UTS dengan tambahan fitur lokasi/penjadwalan/notifikasi, tabel UTS dibanding UAS, package dan izin tambahan, screenshot aktual, hasil pengujian, serta keterbatasan. PDF UTS/UAS, sumber laporan yang dapat diedit, dan pembangun PDF tetap lokal dan tidak diunggah ke GitHub, mengikuti instruksi terbaru pengguna. Klaim hasil hanya dicantumkan setelah diuji. README, dokumentasi teknis, screenshot aplikasi, dan catatan pengujian tetap tersedia di repositori sesuai hasil aktual.

## Kriteria selesai

- Fitur UTS tetap lulus dan pencarian/filter tidak mengulang GET.
- Jarak berubah berdasarkan posisi perangkat; koordinat invalid ditangani; urutan terdekat deterministik.
- Alur detail ke pemilihan waktu, penyimpanan, restart, edit, hapus, izin ditolak, dan kegagalan penyimpanan/penjadwalan terbukti melalui pengujian yang sesuai.
- Halaman Rencana tetap terbaca saat API gagal. Web tidak menjanjikan pengingat sistem yang tidak tersedia.
- Flutter analyze dan seluruh test lulus; build Android dan web diperiksa. Uji runtime Android mencakup GPS emulator, notifikasi, dan screenshot fitur baru. Pengujian iOS/perangkat fisik dilaporkan belum dilakukan jika tidak tersedia.
- Laporan UAS lokal berisi perubahan dan bukti aktual, tanpa menimpa laporan UTS atau mengunggah berkas laporan ke GitHub.
