import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/state_views.dart';
import '../../widgets/umkm_card.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoriteProvider>();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Favorit',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: _buildFavorites(context, provider),
    );
  }

  Widget _buildFavorites(BuildContext context, FavoriteProvider provider) {
    if (provider.isLoading) return const LoadingView();
    if (provider.errorMessage != null) {
      return ErrorView(
        message: provider.errorMessage!,
        onRetry: provider.loadFavorites,
      );
    }
    if (provider.favorites.isEmpty) {
      return const EmptyView(message: 'Belum ada UMKM favorit');
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: _orange,
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFE0B2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_rounded,
                  color: _orangeDark,
                  size: 26,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${provider.favorites.length} UMKM favorit',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'UMKM yang kamu simpan untuk dibuka lagi',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 16),
            itemCount: provider.favorites.length,
            itemBuilder: (context, index) {
              final umkm = provider.favorites[index];
              return UmkmCard(
                umkm: umkm,
                onTap: () => Navigator.pushNamed(
                  context,
                  AppRoutes.umkmDetail,
                  arguments: umkm.id,
                ),
                isFavorite: true,
                onFavoriteTap: () =>
                    _toggleFavorite(context, provider, umkm.id),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    FavoriteProvider provider,
    String umkmId,
  ) async {
    final success = await provider.toggleFavorite(umkmId);
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Favorit gagal diperbarui'),
        ),
      );
    }
  }
}
