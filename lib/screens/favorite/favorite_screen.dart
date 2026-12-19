import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../providers/favorite_provider.dart';
import '../../widgets/state_views.dart';
import '../../widgets/umkm_card.dart';

class FavoriteScreen extends StatelessWidget {
  const FavoriteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavoriteProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Favorit')),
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

    return ListView.builder(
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
          onFavoriteTap: () => _toggleFavorite(context, provider, umkm.id),
        );
      },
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
