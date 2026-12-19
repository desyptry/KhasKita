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
      appBar: AppBar(
        title: Text(
          provider.umkm?.name ?? 'Detail UMKM',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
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
                  ? Theme.of(context).colorScheme.error
                  : null,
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
              child: FilledButton.icon(
                onPressed: _openReviewForm,
                icon: const Icon(Icons.rate_review_outlined),
                label: const Text('Tulis ulasan'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHero(BuildContext context, Umkm umkm) {
    final colors = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colors.primary, colors.tertiary],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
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
                        color: colors.onPrimary.withValues(alpha: 0.8),
                        letterSpacing: 1.2,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      umkm.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            color: colors.onPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              CircleAvatar(
                radius: 28,
                backgroundColor: colors.onPrimary.withValues(alpha: 0.18),
                child: Icon(
                  Icons.storefront_rounded,
                  color: colors.onPrimary,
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
                style: TextStyle(
                  color: colors.onPrimary,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                '• ${umkm.reviewCount} ulasan',
                style: TextStyle(
                  color: colors.onPrimary.withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          if (umkm.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              umkm.description,
              style: TextStyle(
                color: colors.onPrimary.withValues(alpha: 0.92),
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                Icons.location_on_outlined,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Alamat', style: Theme.of(context).textTheme.labelLarge),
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
          child: Text(title, style: Theme.of(context).textTheme.titleLarge),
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
        color: Theme.of(context).colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(message, textAlign: TextAlign.center),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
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
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (product.isKhas) ...[
                    const SizedBox(height: 5),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Khas daerah',
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: colors.onSecondaryContainer),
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
          color: Theme.of(context).colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Icon(
          Icons.restaurant_rounded,
          color: Theme.of(context).colorScheme.onPrimaryContainer,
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
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Icon(
            Icons.broken_image_outlined,
            color: Theme.of(context).colorScheme.onPrimaryContainer,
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
    if (promoPrice == null) return Text('Rp ${product.price}');

    return Wrap(
      spacing: 8,
      runSpacing: 2,
      children: [
        Text(
          'Rp ${product.price}',
          style: Theme.of(context).textTheme.bodySmall
              ?.copyWith(decoration: TextDecoration.lineThrough),
        ),
        Text(
          'Rp $promoPrice',
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
            fontWeight: FontWeight.bold,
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
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  child: Text(
                    review.userName.isEmpty
                        ? '?'
                        : review.userName.substring(0, 1).toUpperCase(),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    review.userName,
                    style: Theme.of(context).textTheme.titleSmall,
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
