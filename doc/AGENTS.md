# AGENTS.md: aturan untuk agen AI

Sebelum menulis kode, baca `docs/PRD.md`, `docs/ARCHITECTURE.md`, dan `docs/TASKS.md`.

## Aturan kerja

1. Kerjakan satu task (ID di TASKS.md) dalam satu waktu.
2. Hanya ubah file milik task tersebut. Jika perlu mengubah kontrak, model, route, `main.dart`, atau file anggota lain, berhenti dan beri tahu pengguna.
3. Pakai nama method, provider, route, dan field persis seperti ARCHITECTURE.md. Jangan menambah method ke kontrak.
4. Alur selalu Screen → Provider → Repository. Screen tidak boleh mengimpor repository atau Supabase.
5. Halaman yang memuat data wajib menangani loading, kosong, dan gagal. Form wajib divalidasi.
6. Jangan menaruh data dummy di screen.
7. Jangan menulis API key, token, atau password di kode.
8. Jangan menambah package tanpa persetujuan tim.
9. Tulis kode sesederhana mungkin, karena mahasiswa harus bisa menjelaskan dan mengubahnya tanpa AI.
10. Setelah selesai, jelaskan alurnya dalam Bahasa Indonesia: UI → provider → repository.
11. Format commit: `T09: halaman pencarian`.

## Aturan Wajib Pencatatan AI-Log (Otomatis oleh Agen)

Setiap kali selesai mengerjakan satu task, fitur, atau perbaikan bug:

1. Agen WAJIB otomatis menambahkan catatan baru (append, jangan hapus catatan lama) ke berkas `docs/ai-log/<NIM_atau_Nama>.md`.
2. Isi setiap catatan wajib singkat dan memuat:

   * Tanggal & ID Task (misal: 2026-12-10 | T03 - Form Laporan)
   * Prompt Asli: (salin persis perintah pengguna apa adanya, jangan diubah)
   * Tindakan Agen: (maks. 4 baris: ringkasan solusi & daftar file yang diubah)
   * Verifikasi Mahasiswa: [diisi mahasiswa setelah cek di HP & paham kodenya]
3. Dilarang menulis API key, token, atau password ke dalam ai-log.

