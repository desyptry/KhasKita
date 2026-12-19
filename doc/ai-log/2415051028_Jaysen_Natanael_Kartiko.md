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

## 2026-12-18 | Improvement - Pencarian
* Prompt Asli:
  beri improvement pada bagian task saya karena terasa sederhana. daftar improvement dari aku:
  1. tambahkan tempat search by keyword di halaman pencarian
  2. untuk bagian search by kabupaten bentuknya jangan widthnya terlalu lebar, tambahkan juga icon lokasi. pencarian lokasi juga nanti akan mengambil lokasi dari gps dan akan mensinkronkan lokasi gps dengan letak kabupaten. jadi otomatis menyesuaikan isinya. (menggunakan akses gps)
  3. tambahkan data dummy umkm dan barang yang dijualnya untuk proses tes filter
  4. tambahkan filter kategori barang.
  5. improve card daftar barang yang dijual di umkmnya, nanti di card umkm ada list barang yang dijual beserta fotonya.
  6. tambahkan fitur yang sekiranya perlu di screen pencarian ini.
* Tindakan Agen:
  - Menambahkan pencarian kata kunci, kontrol kabupaten ringkas, tombol lokasi, jumlah hasil, dan filter kategori UMKM.
  - Kartu kini menampilkan semua produk beserta gambar URL atau fallback; fixture filter diperluas hanya untuk tes.
  - GPS memakai LocationService yang sekarang masih dummy; akses GPS asli menunggu implementasi T06 oleh B.
  - File: `lib/providers/search_provider.dart`, `lib/screens/search/search_screen.dart`, `lib/screens/search/filter_screen.dart`, `lib/widgets/umkm_card.dart`, `test/search_test.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-18 | Data Dummy - UMKM dan Produk
* Prompt Asli: tambahkan data dummynya
* Tindakan Agen:
  - Menambah 9 UMKM (total 11), 19 produk (total 22), dan review dummy lintas kabupaten/kategori; satu UMKM hanya memiliki produk non-khas untuk menguji penyaringan.
  - Menambahkan tes yang memastikan data baru tampil per kabupaten dan produk non-khas saja tidak muncul pada pencarian.
  - File: `lib/repositories/fake/dummy_data.dart`, `test/search_test.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]

## 2026-12-18 | T12 - Detail UMKM
* Prompt Asli: agar sekalian saya kerjakan bagian pencarian dan card, saya akan melanjutkan ke T12, yaitu ke detail card. nantinya untuk review akan diarahkan ke route review (tapi halaman itu akan dikerjakan orang lain) dan like akan tetap seperti like yang tadi kamu kerjkan, buat tampilan semenarik mungkin.
* Tindakan Agen:
  - Mengimplementasikan detail UMKM, produk/harga, alamat, rating, ulasan, loading/error/kosong, dan refresh tarik.
  - Menghubungkan like ke FavoriteProvider dan tombol ulasan ke route review; memuat ulang detail bila route mengembalikan sukses.
  - File: `lib/providers/detail_provider.dart`, `lib/screens/detail/detail_screen.dart`, `test/detail_test.dart`.
* Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]
