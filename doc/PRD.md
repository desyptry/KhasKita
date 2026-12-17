# PRD: KhasKita (nama sementara)

Proyek UAS Pengembangan Aplikasi Mobile · Tim 5 orang · Tenggat Sabtu, 19 Desember 2026

## 1. Masalah

Orang yang berkunjung ke suatu daerah kesulitan mencari produk UMKM, terutama oleh-oleh khas. UMKM lokal juga butuh tempat untuk mempromosikan barangnya.

## 2. Solusi

Aplikasi Flutter yang membaca kabupaten/kota pengguna dari GPS, lalu merekomendasikan UMKM penjual barang khas daerah itu beserta promonya. Pengguna bisa mencari daerah lain, menyimpan favorit, dan memberi review. Pemilik mengelola data usaha dan barangnya, serta membaca review.

## 3. Pengguna

| Peran | Screen (tombol navigasi) | Kebutuhan |
|---|---|---|
| Pengguna | Beranda, Pencarian, Review, Profil | Menemukan dan menilai barang khas |
| Pemilik UMKM | Dashboard, Barang, Profil | Mempromosikan usaha dan membaca masukan |

Peran dipilih saat daftar. Screen Profil dipakai bersama oleh kedua peran.

## 4. Skenario pengguna

**S1. Baru tiba di suatu daerah.** Dina sampai di Singaraja dan ingin membeli oleh-oleh. Setelah login, Beranda mendeteksi Buleleng lalu menampilkan rekomendasi dan promo. Dina membuka satu UMKM, melihat barang dan harganya, lalu menekan tombol love.

**S2. Merencanakan belanja.** Besok Dina ke Gianyar. Di Pencarian ia memilih Gianyar, lalu memfilter rating minimal 4 dan harga Rp10.000–50.000. Yang muncul hanya UMKM yang menjual barang khas di sana.

**S3. Setelah belanja.** Dina memberi bintang 5 dan komentar. Review muncul di detail UMKM, di screen Review miliknya, dan di Dashboard pemilik.

**S4. Pemilik mulai promosi.** Pak Made mendaftar sebagai pemilik dan mengisi data UMKM. Ia menambah barang dengan foto dari kamera, menandainya sebagai barang khas, dan mengisi harga promo.

**S5. Pemilik memantau.** Pak Made membuka Dashboard, melihat rata-rata rating dan review, lalu memperbarui harga barang.

**S6. Kondisi gagal.** Jika GPS mati atau izin ditolak, muncul pesan dan pilihan kabupaten manual. Jika internet putus, muncul pesan gagal dan tombol "Coba lagi". Jika hasil kosong, muncul "Belum ada UMKM di daerah ini".

## 5. User story

| ID | User story | Kriteria berhasil |
|----------|-----------------------------------------------------|-------------------------------------|
| US-01 | Sebagai pengguna/pemilik, saya ingin daftar dan login, agar data tersimpan di akun saya | Email valid, password ≥ 6; masuk ke navigasi sesuai peran |
| US-02 | Sebagai pengguna, saya ingin rekomendasi sesuai lokasi, agar cepat menemukan barang khas | Kabupaten dari GPS; urut rating; bisa pilih manual |
| US-03 | Sebagai pengguna, saya ingin melihat promo setempat, agar belanja lebih hemat | Harga asli dicoret, harga promo tampil |
| US-04 | Sebagai pengguna, saya ingin mencari per daerah, agar bisa merencanakan belanja | Hanya UMKM yang punya barang khas |
| US-05 | Sebagai pengguna, saya ingin memfilter hasil, agar sesuai kebutuhan | Alamat, menu, rating, range harga; bisa direset |
| US-06 | Sebagai pengguna, saya ingin melihat detail UMKM, agar yakin sebelum datang | Alamat, kategori, barang, harga, rating, review |
| US-07 | Sebagai pengguna, saya ingin menyimpan favorit, agar mudah dibuka lagi | Love bisa on/off; tetap ada setelah aplikasi ditutup |
| US-08 | Sebagai pengguna, saya ingin memberi review, agar membantu orang lain | Rating 1–5 wajib; komentar ≥ 10 karakter |
| US-09 | Sebagai pengguna, saya ingin melihat review saya, agar ingat pengalaman saya | Hanya review milik sendiri |
| US-10 | Sebagai pemilik, saya ingin mengelola data UMKM, agar informasinya benar | Tambah, lihat, ubah, hapus dengan konfirmasi |
| US-11 | Sebagai pemilik, saya ingin mengelola barang, agar etalase selalu baru | CRUD, foto kamera/galeri, harga promo < harga asli |
| US-12 | Sebagai pemilik, saya ingin membaca review, agar tahu masukan pelanggan | Rata-rata rating dan daftar review UMKM sendiri |
| US-13 | Sebagai pengguna/pemilik, saya ingin melihat akun dan info aplikasi, agar bisa mengelola sesi | Data akun, logout, halaman Tentang |

## 6. Daftar halaman (15)

Tanda * berarti screen di tombol navigasi.

| No | Halaman | Isi dan data | Story | PIC |
|-----|----------------------|------------------------------------------|------------|------|
| 1 | Login | Email, password | US-01 | A |
| 2 | Register | Nama, email, password, peran | US-01 | A |
| 3 | Beranda* | Lokasi, rekomendasi, promo | US-02, 03 | B |
| 4 | Review Saya* | Review milik sendiri | US-09 | B |
| 5 | Profil* | Data akun, logout | US-13 | B |
| 6 | Tentang Aplikasi | Deskripsi, NIM dan nama anggota | US-13 | B |
| 7 | Pencarian* | Pilih daerah, kartu UMKM | US-04 | C |
| 8 | Filter | Alamat, menu, rating, range harga | US-05 | C |
| 9 | Favorit | UMKM yang disukai | US-07 | C |
| 10 | Detail UMKM | Info, barang, review, love | US-06, 07 | D |
| 11 | Dashboard* | Data UMKM, rating, review | US-12 | D |
| 12 | Form UMKM | Tambah, ubah, hapus UMKM | US-10 | D |
| 13 | Kelola Barang* | Daftar dan hapus barang | US-11 | E |
| 14 | Form Barang | Foto, nama, harga, promo, khas | US-11 | E |
| 15 | Form Review | Bintang dan komentar | US-08 | E |

Kartu UMKM (Beranda, Pencarian, Favorit) berisi foto barang, nama UMKM, rating, kategori, serta menu dan harga.

## 7. Wajib di semua halaman

- Halaman yang memuat data punya keadaan loading, kosong, dan gagal.
- Semua form divalidasi sebelum dikirim.
- Tidak ada API key atau password di repository; hak akses diatur dengan RLS.
- APK final memakai data asli dari Supabase, bukan dummy.

## 8. Di luar cakupan

Pembayaran atau pemesanan online, chat, peta dan navigasi, panel admin, verifikasi UMKM.

## 9. Asumsi (sepakati bersama)

- Daerah awal adalah 9 kabupaten/kota di Bali.
- "Barang khas" ditentukan pemilik lewat centang di Form Barang.
- Promo berupa harga promo pada barang.
- Satu akun pemilik mengelola satu UMKM.

