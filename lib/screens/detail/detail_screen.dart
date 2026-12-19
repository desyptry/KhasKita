import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../models/product.dart';
import '../../models/review.dart';
import '../../models/umkm.dart';
import '../../providers/detail_provider.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/state_views.dart';

class DetailScreen extends StatefulWidget {
  const DetailScreen({super.key, required this.umkmId});

  final String umkmId;

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DetailProvider>().loadDetail(widget.umkmId);
      context.read<FavoriteProvider>().loadFavorites();
    });
  }

  @override
  void didUpdateWidget(covariant DetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.umkmId != widget.umkmId) {
      context.read<DetailProvider>().loadDetail(widget.umkmId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DetailProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          provider.umkm?.name ?? 'Detail UMKM',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            tooltip: favoriteProvider.isFavorite(widget.umkmId)
                ? 'Hapus dari favorit'
                : 'Tambahkan ke favorit',
            onPressed: () => _toggleFavorite(favoriteProvider),
            icon: Icon(
              favoriteProvider.isFavorite(widget.umkmId)
                  ? Icons.favorite
                  : Icons.favorite_border,
              color: favoriteProvider.isFavorite(widget.umkmId)
                  ? Colors.red.shade300
                  : Colors.white,
            ),
          ),
        ],
      ),
      body: _buildBody(provider),
    );
  }

  Widget _buildBody(DetailProvider provider) {
    if (provider.isLoading) return const LoadingView();
    if (provider.errorMessage != null) {
      return ErrorView(
        message: provider.errorMessage!,
        onRetry: () => provider.loadDetail(widget.umkmId),
      );
    }

    final umkm = provider.umkm;
    if (umkm == null) {
      return const EmptyView(message: 'UMKM tidak ditemukan');
    }

    return RefreshIndicator(
      color: _orange,
      onRefresh: () => provider.loadDetail(widget.umkmId),
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHero(context, umkm),
            const SizedBox(height: 16),
            _buildAddressCard(context, umkm),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'Produk',
              trailing: Text('${umkm.products.length} barang'),
            ),
            const SizedBox(height: 8),
            if (umkm.products.isEmpty)
              const _SectionMessage(message: 'Belum ada produk yang tersedia')
            else
              for (final product in umkm.products)
                _ProductCard(product: product),
            const SizedBox(height: 24),
            _SectionTitle(
              title: 'Ulasan',
              trailing: Text('${provider.reviews.length} ulasan'),
            ),
            const SizedBox(height: 8),
            if (provider.reviews.isEmpty)
              const _SectionMessage(
                message:
                    'Belum ada ulasan. Jadilah yang pertama memberi ulasan.',
              )
            else
              for (final review in provider.reviews)
                _ReviewCard(review: review),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _openReviewForm,
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text(
                  'Tulis ulasan',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, Umkm umkm) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFF9800), Color(0xFFE65100)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33F57C00),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      umkm.category.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      umkm.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 28,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Colors.amber, size: 22),
              const SizedBox(width: 4),
              Text(
                umkm.avgRating.toStringAsFixed(1),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '• ${umkm.reviewCount} ulasan',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.85)),
              ),
            ],
          ),
          if (umkm.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              umkm.description,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.92),
                height: 1.4,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAddressCard(BuildContext context, Umkm umkm) {
    return Card(
      margin: EdgeInsets.zero,
      elevation: 2,
      shadowColor: const Color(0x33F57C00),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFFFE0B2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.location_on_outlined, color: _orangeDark),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Alamat',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: _orangeDark,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('${umkm.address}, ${umkm.regency}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openReviewForm() async {
    final submitted = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.reviewForm,
      arguments: widget.umkmId,
    );
    if (submitted == true && mounted) {
      await context.read<DetailProvider>().loadDetail(widget.umkmId);
    }
  }

  Future<void> _toggleFavorite(FavoriteProvider provider) async {
    final success = await provider.toggleFavorite(widget.umkmId);
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Favorit gagal diperbarui'),
        ),
      );
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, required this.trailing});

  final String title;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: const Color(0xFFE65100),
            ),
          ),
        ),
        trailing,
      ],
    );
  }
}

class _SectionMessage extends StatelessWidget {
  const _SectionMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFE0B2).withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF8D4E00)),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shadowColor: const Color(0x33F57C00),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _ProductImage(imageUrl: product.imageUrl),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  if (product.isKhas) ...[
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE0B2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'Khas daerah',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFE65100),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 7),
                  _ProductPrice(product: product),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductImage extends StatelessWidget {
  const _ProductImage({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    if (url == null || url.isEmpty) {
      return Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: const Color(0xFFFFE0B2),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.restaurant_rounded,
          color: Color(0xFFE65100),
          size: 32,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.network(
        url,
        width: 76,
        height: 76,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 76,
          height: 76,
          color: const Color(0xFFFFE0B2),
          child: const Icon(
            Icons.broken_image_outlined,
            color: Color(0xFFE65100),
          ),
        ),
      ),
    );
  }
}

class _ProductPrice extends StatelessWidget {
  const _ProductPrice({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final promoPrice = product.promoPrice;
    if (promoPrice == null) {
      return Text(
        'Rp ${product.price}',
        style: const TextStyle(
          fontWeight: FontWeight.w600,
          color: Color(0xFFE65100),
        ),
      );
    }

    return Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Rp ${product.price}',
          style: const TextStyle(
            fontSize: 12,
            decoration: TextDecoration.lineThrough,
            color: Colors.brown,
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: const Color(0xFFFFE0B2),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            'Rp $promoPrice',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFFE65100),
            ),
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 2,
      shadowColor: const Color(0x33F57C00),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  backgroundColor: const Color(0xFFFFE0B2),
                  child: Text(
                    review.userName.isEmpty
                        ? '?'
                        : review.userName.substring(0, 1).toUpperCase(),
                    style: const TextStyle(
                      color: Color(0xFFE65100),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    review.userName,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
                Text(
                  _formatDate(review.createdAt),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ReviewRating(rating: review.rating),
            const SizedBox(height: 8),
            Text(review.comment),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }
}

class _ReviewRating extends StatelessWidget {
  const _ReviewRating({required this.rating});

  final int rating;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var index = 1; index <= 5; index++)
          Icon(
            index <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
            size: 18,
            color: Colors.amber,
          ),
      ],
    );
  }
}
