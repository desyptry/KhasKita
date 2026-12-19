import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/app_routes.dart';
import '../../models/search_filter.dart';
import '../../models/umkm.dart';
import '../../providers/favorite_provider.dart';
import '../../providers/search_provider.dart';
import '../../widgets/state_views.dart';
import '../../widgets/umkm_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().loadInitial();
      context.read<FavoriteProvider>().loadFavorites();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pencarian'),
        actions: [
          IconButton(
            tooltip: 'Favorit',
            icon: const Icon(Icons.favorite_border),
            onPressed: () => Navigator.pushNamed(context, AppRoutes.favorites),
          ),
          IconButton(
            tooltip: 'Filter pencarian',
            icon: const Icon(Icons.filter_list),
            onPressed: () => _openFilter(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: DropdownButtonFormField<String>(
              initialValue: provider.regency,
              decoration: const InputDecoration(
                labelText: 'Kabupaten/Kota',
                border: OutlineInputBorder(),
              ),
              items: [
                for (final regency in AppConstants.regencies)
                  DropdownMenuItem(value: regency, child: Text(regency)),
              ],
              onChanged: (regency) {
                if (regency != null) {
                  context.read<SearchProvider>().search(regency);
                }
              },
            ),
          ),
          Expanded(
            child: _buildResults(
              provider.isLoading,
              provider.errorMessage,
              provider.results,
              provider.search,
              provider.regency,
              favoriteProvider,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openFilter(BuildContext context) async {
    final selectedFilter = await Navigator.pushNamed<SearchFilter>(
      context,
      AppRoutes.searchFilter,
    );
    if (!context.mounted || selectedFilter == null) return;
    await context.read<SearchProvider>().applyFilter(selectedFilter);
  }

  Widget _buildResults(
    bool isLoading,
    String? errorMessage,
    List<Umkm> results,
    Future<void> Function(String) retrySearch,
    String regency,
    FavoriteProvider favoriteProvider,
  ) {
    if (isLoading) return const LoadingView();
    if (errorMessage != null) {
      return ErrorView(
        message: errorMessage,
        onRetry: () => retrySearch(regency),
      );
    }
    if (results.isEmpty) {
      return const EmptyView(
        message: 'Belum ada UMKM barang khas di daerah ini',
      );
    }

    return ListView.builder(
      itemCount: results.length,
      itemBuilder: (context, index) {
        final umkm = results[index];
        return UmkmCard(
          umkm: umkm,
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.umkmDetail,
            arguments: umkm.id,
          ),
          isFavorite: favoriteProvider.isFavorite(umkm.id),
          onFavoriteTap: () =>
              _toggleFavorite(context, favoriteProvider, umkm.id),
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
