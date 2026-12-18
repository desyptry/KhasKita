import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/review_form_provider.dart';

class ReviewFormScreen extends StatefulWidget {
  const ReviewFormScreen({super.key, required this.umkmId});

  final String umkmId;

  @override
  State<ReviewFormScreen> createState() => _ReviewFormScreenState();
}

class _ReviewFormScreenState extends State<ReviewFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();

  int? _rating;
  String? _ratingError;

  @override
  void dispose() {
    // Lepaskan controller komentar saat halaman ditutup.
    _commentController.dispose();
    super.dispose();
  }

  // Validasi rating dan komentar, lalu kirim review melalui provider.
  Future<void> _submitReview() async {
    // Tampilkan validasi rating jika pengguna belum memilih bintang.
    setState(() {
      _ratingError = _rating == null
          ? 'Pilih rating bintang terlebih dahulu'
          : null;
    });
    // Jalankan validasi komentar sebelum mengirim ke provider.
    final isCommentValid = _formKey.currentState!.validate();
    if (_rating == null || !isCommentValid) return;

    if (widget.umkmId.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('UMKM tidak ditemukan')));
      return;
    }

    // Ambil aksi submit dari provider, bukan memanggil repository dari screen.
    final provider = context.read<ReviewFormProvider>();
    final success = await provider.submitReview(
      umkmId: widget.umkmId,
      rating: _rating!,
      comment: _commentController.text.trim(),
    );
    if (!mounted) return;

    if (success) {
      // Kembalikan true agar pemanggil mengetahui review berhasil.
      Navigator.pop(context, true);
    } else {
      // Tampilkan pesan error dari provider jika repository gagal.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Review gagal dikirim'),
        ),
      );
    }
  }

  // Komentar wajib diisi dan minimal sepuluh karakter.
  String? _validateComment(String? value) {
    final comment = value?.trim() ?? '';
    if (comment.isEmpty) return 'Komentar wajib diisi';
    if (comment.length < 10) return 'Komentar minimal 10 karakter';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    // Amati loading agar kontrol input dan tombol mengikuti status provider.
    final provider = context.watch<ReviewFormProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Form Review')),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Beri rating',
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(5, (index) {
                    final value = index + 1;
                    return IconButton(
                      key: ValueKey('rating-star-$value'),
                      tooltip: 'Rating $value bintang',
                      onPressed: provider.isLoading
                          ? null
                          : () => setState(() {
                              // Perbarui rating pilihan dan bersihkan errornya.
                              _rating = value;
                              _ratingError = null;
                            }),
                      icon: Icon(
                        value <= (_rating ?? 0)
                            ? Icons.star
                            : Icons.star_border,
                        color: Colors.amber,
                        size: 36,
                      ),
                    );
                  }),
                ),
                if (_ratingError != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      _ratingError!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                if (_rating != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 20),
                    child: Text(
                      '$_rating dari 5 bintang',
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  const SizedBox(height: 20),
                TextFormField(
                  controller: _commentController,
                  enabled: !provider.isLoading,
                  decoration: const InputDecoration(
                    labelText: 'Komentar',
                    hintText: 'Ceritakan pengalaman Anda',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  minLines: 4,
                  maxLines: 6,
                  textCapitalization: TextCapitalization.sentences,
                  validator: _validateComment,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 48,
                  child: FilledButton(
                    onPressed: provider.isLoading ? null : _submitReview,
                    child: provider.isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Kirim Review'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
