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
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  final _formKey = GlobalKey<FormState>();
  final _commentController = TextEditingController();

  int? _rating;
  String? _ratingError;

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  Future<void> _submitReview() async {
    setState(() {
      _ratingError = _rating == null
          ? 'Pilih rating bintang terlebih dahulu'
          : null;
    });
    final isCommentValid = _formKey.currentState!.validate();
    if (_rating == null || !isCommentValid) return;

    if (widget.umkmId.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('UMKM tidak ditemukan')));
      return;
    }

    final provider = context.read<ReviewFormProvider>();
    final success = await provider.submitReview(
      umkmId: widget.umkmId,
      rating: _rating!,
      comment: _commentController.text.trim(),
    );
    if (!mounted) return;

    if (success) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Review gagal dikirim'),
        ),
      );
    }
  }

  String? _validateComment(String? value) {
    final comment = value?.trim() ?? '';
    if (comment.isEmpty) return 'Komentar wajib diisi';
    if (comment.length < 10) return 'Komentar minimal 10 karakter';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ReviewFormProvider>();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Form Review',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ikon medium di atas form
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFE0B2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.rate_review_rounded,
                      size: 40,
                      color: Color(0xFFE65100),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Bagaimana pengalamanmu?',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: _orangeDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Bantu orang lain dengan ulasanmu',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: Colors.brown.shade400),
                  ),
                  const SizedBox(height: 24),

                  // Card form
                  Card(
                    elevation: 2,
                    shadowColor: const Color(0x33F57C00),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Text(
                            'Beri rating',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w600),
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
                                        _rating = value;
                                        _ratingError = null;
                                      }),
                                icon: Icon(
                                  value <= (_rating ?? 0)
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  color: Colors.amber,
                                  size: 38,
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
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                '$_rating dari 5 bintang',
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: _orangeDark,
                                ),
                              ),
                            ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _commentController,
                            enabled: !provider.isLoading,
                            decoration: const InputDecoration(
                              labelText: 'Komentar',
                              hintText: 'Ceritakan pengalaman Anda',
                              prefixIcon: Icon(Icons.comment_outlined),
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
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _orange,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              onPressed: provider.isLoading
                                  ? null
                                  : _submitReview,
                              child: provider.isLoading
                                  ? const SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Text(
                                      'Kirim Review',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
