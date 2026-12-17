# KhasKita

Aplikasi Flutter untuk menemukan produk UMKM dan oleh-oleh khas daerah berdasarkan lokasi pengguna (GPS), lengkap dengan promo, favorit, dan review.

Proyek UAS Pengembangan Aplikasi Mobile · Tim 5 orang.

## Prasyarat

- Flutter SDK (versi stable terbaru)
- Dart SDK (sudah termasuk di Flutter)
- Android Studio / VS Code dengan plugin Flutter
- Emulator Android atau perangkat fisik (HP) dengan mode Developer Options aktif
- Git

## Cara Menjalankan (Mode Dummy — Tanpa Supabase)

Mode ini adalah mode bawaan (`USE_DUMMY=true`). Aplikasi berjalan sepenuhnya dengan data dummy dari `repositories/fake/dummy_data.dart`, sehingga tidak membutuhkan koneksi ke Supabase.

### 1. Clone repositori

```bash
git clone <URL_REPO_ANDA>
cd khaskita
```

### 2. Salin file environment

```bash
cp env.example.json env.json
```

> **Catatan:** `env.json` sudah masuk `.gitignore`. Jangan pernah meng-commit file ini karena berisi kredensial. Yang di-commit hanya `env.example.json`.

Jika belum ada `env.example.json`, buat file tersebut dengan isi:

```json
{
  "SUPABASE_URL": "",
  "SUPABASE_ANON_KEY": "",
  "USE_DUMMY": "true"
}
```

### 3. Ambil package

```bash
flutter pub get
```

### 4. Jalankan aplikasi

```bash
flutter run
```

Karena `USE_DUMMY` bernilai `true` secara default, aplikasi otomatis memakai repository fake. Tidak perlu mengisi `SUPABASE_URL` atau `SUPABASE_ANON_KEY`.

### Akun Dummy

| Peran         | Email           | Password |
| ------------- | --------------- | -------- |
| Pengguna      | user@demo.com   | 123456   |
| Pemilik UMKM  | owner@demo.com  | 123456   |

## Cara Menjalankan (Mode Supabase — Data Asli)

Mode ini dipakai saat integrasi (T18) dan build APK release (T19).

### 1. Siapkan `env.json`

Isi `env.json` dengan kredensial proyek Supabase Anda:

```json
{
  "SUPABASE_URL": "https://xxxxx.supabase.co",
  "SUPABASE_ANON_KEY": "eyJhbGciOi...",
  "USE_DUMMY": "false"
}
```

> **Penting:** Gunakan hanya **anon key**. Jangan pernah memakai **service_role key** di aplikasi.

### 2. Jalankan dengan `--dart-define-from-file`

```bash
flutter run --dart-define-from-file=env.json
```

Atau jika ingin memaksa mode dummy meskipun `env.json` berisi `USE_DUMMY: "false"`:

```bash
flutter run --dart-define=USE_DUMMY=true
```

## Build APK Release

```bash
flutter build apk --release --dart-define-from-file=env.json
```

Hasil build ada di:

```text
build/app/outputs/flutter-apk/app-release.apk
```

## Struktur Proyek Singkat

```text
lib/
├── main.dart              # Registrasi provider & route
├── core/                  # app_routes, app_constants, app_exception
├── models/                # AppUser, Umkm, Product, Review, SearchFilter
├── repositories/          # Kontrak (abstract class)
│   ├── fake/              # Implementasi dummy + dummy_data.dart
│   └── supabase/          # Implementasi data asli
├── services/              # location_service.dart
├── providers/             # Satu file per provider
├── widgets/               # state_views.dart, umkm_card.dart
└── screens/               # Halaman per modul (shell, auth, home, search, dll.)
```

## Alur Kerja Git

- `main` berisi fondasi (T00) yang sudah di-push lebih dulu.
- Setiap anggota membuat branch `feat/<modul>`.
- Gabungkan lewat Pull Request sedikit-sedikit, jangan menumpuk di akhir.
- Format commit diawali ID task, contoh: `T09: halaman pencarian`.

## Aturan Penting untuk Kontributor

- Baca `AGENTS.md`, `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan `docs/TASKS.md` sebelum menulis kode.
- Hanya ubah file milik task Anda. Jika perlu mengubah kontrak, model, route, `main.dart`, atau file anggota lain, berhenti dan beri tahu pengguna.
- Alur wajib: **Screen → Provider → Repository**. Screen tidak boleh mengimpor repository atau Supabase.
- Halaman yang memuat data wajib menangani **loading**, **kosong**, dan **gagal**.
- Jangan menaruh data dummy di screen.
- Jangan menambah package tanpa persetujuan tim.
- Setiap selesai task, catat di `docs/ai-log/<NIM_atau_Nama>.md`.