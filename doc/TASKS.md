# TASKS: KhasKita

## Anggota

| Kode | NIM dan Nama | GitHub | Modul | File / folder utama |
| --- | --- | --- | --- | --- |
| A | 2415051006 Putu Budha Aditya | @budhaaditya12323-boop | Backend + Login dan Register | `repositories/`, `screens/auth/` |
| B | 2415051089 Ni Luh Meka Purwani | @mekapurwani | Beranda, Review, Profil | `home/`, `my_review/`, `profile/`, `services/` |
| C | 2415051028 Jaysen Natanael Kartiko | @jaysen-kartiko | Pencarian | `search/`, `favorite/` |
| D | 2415051078 Komang Widyasari Devi | @widyasaridevi-code | Dashboard + Detail UMKM | `dashboard/`, `detail/` |
| E | 2415051002 Luh Desy Putri Yanti | @desyptry | Barang + Form Review | `product/`, `review_form/` |

Tiap anggota juga memegang file provider miliknya (lihat ARCHITECTURE.md bagian 8).

## Jadwal

| Kapan | Target |
| --- | --- |
| Kamis 17 Des | T00 di-push; semua mulai dengan dummy; A menyiapkan Supabase (T01) |
| Jumat 18 Des, siang | Semua halaman jalan dengan dummy; repository asli selesai |
| Jumat 18 Des, sore–malam | Integrasi (`USE_DUMMY=false`) dan uji di HP |
| Sabtu 19 Des | Perbaikan bug, APK, video, PDF, kumpul (cek jam tutup E-Learning) |

## Alur Git

* T00 masuk `main` lebih dulu. Setelah itu tiap orang membuat branch `feat/<modul>`.
* Gabungkan lewat Pull Request sedikit-sedikit, jangan menumpuk di akhir.
* Commit dari akun pribadi dan diawali ID task.

## Daftar task

Status: ☐ belum, ◐ dikerjakan, ☑ selesai.

### Fondasi (dikerjakan pertama)

| ID | PIC | Task | Kriteria uji | Status |
| --- | --- | --- | --- | --- |
| T00 | A | Proyek Flutter dan paket, folder, model, kontrak, fake repo + data dummy, route + halaman kosong, shell, widget bersama, `UmkmCard` sederhana, `LocationService` dummy, semua provider kosong terdaftar, `.gitignore`, batasi gradle agar tidak terlalu banyak makan resource (asumsi paling minimal 4gb ram), tambahkan manifest android untuk akses internet dan perizinan gps dan yang dibutuhkan lainnya (kalau ada), pakai `.env` (`flutter_env`) | `flutter run` jalan; dua akun dummy masuk ke navigasi masing-masing | ☐ |

### A: Backend + Auth

| ID | Task | Kriteria uji | Status |
| --- | --- | --- | --- |
| T01 | Supabase: tabel, RLS, trigger profil, bucket foto | Akun lain tidak bisa mengubah data kita | ☐ |
| T02 | Login, Register, `SupabaseAuthRepository` | Daftar dua peran; salah password dan email ganda memunculkan pesan | ☐ |
| T03 | `SupabaseUmkmRepository`, `SupabaseProductRepository` | Semua method sesuai kontrak, termasuk unggah foto | ☐ |
| T04 | `SupabaseReviewRepository`, `SupabaseFavoriteRepository` | Data tetap ada setelah aplikasi ditutup | ☐ |

### B: Beranda, Review, Profil

| ID | Task | Kriteria uji | Status |
| --- | --- | --- | --- |
| T05 | Beranda: rekomendasi dan promo | Kartu tampil; diketuk membuka Detail | ☐ |
| T06 | `LocationService` GPS + pilih kabupaten manual | GPS aktif: kabupaten benar; GPS mati atau ditolak: pesan dan dropdown | ☐ |
| T07 | Review Saya | Hanya review sendiri; ada keadaan kosong | ☐ |
| T08 | Profil dan Tentang | Logout kembali ke Login; NIM dan nama semua anggota tampil | ☐ |

### C: Pencarian

| ID | Task | Kriteria uji | Status |
| --- | --- | --- | --- |
| T09 | Pencarian dan `UmkmCard` | Pilih daerah: hanya UMKM dengan barang khas | ☐ |
| T10 | Filter | Keempat filter bisa digabung dan direset; harga min ≤ maks | ☐ |
| T11 | Favorit dan tombol love | Love di kartu muncul di Favorit; dilepas lalu hilang | ☐ |

### D: Dashboard + Detail

| ID | Task | Kriteria uji | Status |
| --- | --- | --- | --- |
| T12 | Detail UMKM | Info, barang, harga, review, love; data dimuat ulang setelah kirim review | ☐ |
| T13 | Dashboard | Rating rata-rata dan review; pemilik baru melihat tombol "Buat UMKM" | ☐ |
| T14 | Form UMKM | Tambah, ubah, hapus; field wajib; konfirmasi hapus | ☐ |

### E: Barang + Form Review

| ID | Task | Kriteria uji | Status |
| --- | --- | --- | --- |
| T15 | Kelola Barang | Daftar dan hapus dengan konfirmasi; pesan jika UMKM belum dibuat | ☐ |
| T16 | Form Barang | Foto kamera/galeri; harga > 0; promo < harga; centang khas | ☐ |
| T17 | Form Review | Bintang wajib; komentar ≥ 10 karakter; tombol nonaktif saat mengirim | ☐ |

### Penutup

| ID | PIC | Task | Kriteria uji | Status |
| --- | --- | --- | --- | --- |
| T18 | Semua | Integrasi data asli; tiap anggota membuat 1 akun pemilik berisi 1 UMKM dan 3 barang (Buleleng dan Gianyar) | Skenario S1–S6 di PRD lolos di HP | ☐ |
| T19 | A | Izin Android, APK release, GitHub Releases | APK terpasang di HP lain dan datanya dari Supabase | ☐ |
| T20 | Semua | Video demo 5–6 menit, Form 1–6, README | Semua berkas terkumpul | ☐ |

Build APK:

```bash
flutter build apk --release --dart-define-from-file=env.json
```

## Sebelum presentasi

Setiap anggota harus bisa menjelaskan satu alur miliknya, dari screen ke provider sampai method di repository Supabase, lalu mengubahnya sedikit tanpa AI. Minta A menjelaskan method yang dipanggil provider kalian.

