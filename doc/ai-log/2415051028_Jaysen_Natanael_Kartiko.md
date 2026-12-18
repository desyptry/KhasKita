## 2026-12-18 | T09 - Pencarian dan UmkmCard
* Prompt Asli: baca folder doc yang berisi: agents.md, architecture.md, prd.md, dan tasks.md. jika kamu melihat tasks, ada identitas yaitu Jaysen Natanael Kartiko yang mengerjakan bagian C termasuk yang ada di PRD. Ubah hanya yang menjadi domain pekerjaan saya jangan mengubah domain pekerjaan anggota yang lain. kamu juga terlebih dahulu perlu melihat file file lain yang berhubungan dengan tugas saya yang telah dibuat sebelumnya. beri saya beberapa pertanyaan sebelum mengerjakan mulai dari T09, T10, T11. kerjakan satu per satu terlebih dahulu karena kamu perlu melakukan testing lewat flutte test dan flutter analyze untuk memeriksa keberhasilan. jangan ubah main.dart, ikuti yang telah ada sebelumnya. berikan ringkasa perubahan pada setiap tahapan pengerjaan. beritahu saya bagaimana cara melihat hasil pekerjaan dengan mengakses routing dari fitur. data masih menggunakan dummy. jangan lupa membuat ai.log untuk saya. berikan juga prompt untuk mengerjakan masing masing tahap untuk saya kirimkan kembali ke anda untuk mengeksekusi. saat ini baca dulu repository folder project ini, untuk memahami isinya. lalu tahap selanjutnya adalah pengerjaan
* Tindakan Agen:
  - Mengaktifkan pencarian UMKM khas berdasarkan kabupaten dan melengkapi kartu dengan produk, harga, rating, dan gambar/fallback.
  - Menambahkan tes pemilihan daerah dan navigasi ke detail.
  - File: `lib/providers/search_provider.dart`, `lib/screens/search/search_screen.dart`, `lib/widgets/umkm_card.dart`, `test/search_test.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-18 | T10 - Filter
* Prompt Asli: kerjakan T10
* Tindakan Agen:
  - Menambahkan filter alamat, menu khas, rating minimum, dan rentang harga; semua dapat digabung, dan rentang tidak valid ditolak.
  - Reset menghapus seluruh filter; harga produk promo memakai harga promo untuk pencocokan.
  - File: `lib/providers/search_provider.dart`, `lib/screens/search/search_screen.dart`, `lib/screens/search/filter_screen.dart`, `test/search_test.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-18 | T11 - Favorit dan tombol love
* Prompt Asli: lanjutkan t11
* Tindakan Agen:
  - Mengaktifkan load/toggle favorit melalui FavoriteProvider dan repository dummy, termasuk loading, kosong, gagal, serta pesan kegagalan aksi.
  - Menambahkan tombol love pada UmkmCard dan akses route Favorit dari AppBar Pencarian.
  - File: `lib/providers/favorite_provider.dart`, `lib/screens/favorite/favorite_screen.dart`, `lib/screens/search/search_screen.dart`, `lib/widgets/umkm_card.dart`, `test/search_test.dart`, `test/favorite_test.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]
