import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/app_routes.dart';
import '../../models/search_filter.dart';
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
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  late final TextEditingController _keywordController;

  @override
  void initState() {
    super.initState();
    _keywordController = TextEditingController(
      text: context.read<SearchProvider>().keyword,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<SearchProvider>().loadInitial();
      context.read<FavoriteProvider>().loadFavorites();
    });
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<SearchProvider>();
    final favoriteProvider = context.watch<FavoriteProvider>();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Pencarian',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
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
          Container(
            color: _orange,
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Card(
              elevation: 2,
              shadowColor: const Color(0x33F57C00),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: TextField(
                  key: const Key('search-keyword'),
                  controller: _keywordController,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: 'Cari UMKM, produk, atau alamat',
                    prefixIcon: const Icon(Icons.search),
                    border: InputBorder.none,
                    suffixIcon: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (_keywordController.text.isNotEmpty)
                          IconButton(
                            tooltip: 'Hapus kata kunci',
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _keywordController.clear();
                              setState(() {});
                              context.read<SearchProvider>().searchByKeyword(
                                '',
                              );
                            },
                          ),
                        IconButton(
                          tooltip: 'Cari kata kunci',
                          icon: const Icon(Icons.search),
                          onPressed: () => context
                              .read<SearchProvider>()
                              .searchByKeyword(_keywordController.text),
                        ),
                      ],
                    ),
                  ),
                  onChanged: (_) => setState(() {}),
                  onSubmitted: context.read<SearchProvider>().searchByKeyword,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: provider.regency,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Kabupaten/Kota',
                      prefixIcon: Icon(Icons.location_on_outlined),
                      border: OutlineInputBorder(),
                      isDense: true,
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
                const SizedBox(width: 8),
                Container(
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0B2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: IconButton(
                    tooltip: 'Gunakan lokasi saya',
                    color: _orangeDark,
                    onPressed: provider.isLocating
                        ? null
                        : () => _useCurrentLocation(context, provider),
                    icon: provider.isLocating
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _buildResults(context, provider, favoriteProvider)),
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

  Future<void> _useCurrentLocation(
    BuildContext context,
    SearchProvider provider,
  ) async {
    final success = await provider.useCurrentLocation();
    if (!success && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            provider.locationError ??
                provider.errorMessage ??
                'Lokasi tidak dapat ditentukan',
          ),
        ),
      );
    }
  }

  Widget _buildResults(
    BuildContext context,
    SearchProvider provider,
    FavoriteProvider favoriteProvider,
  ) {
    if (provider.isLoading) return const LoadingView();
    if (provider.errorMessage != null) {
      return ErrorView(
        message: provider.errorMessage!,
        onRetry: () => provider.search(provider.regency),
      );
    }
    if (provider.results.isEmpty) {
      return const EmptyView(
        message: 'Belum ada UMKM barang khas di daerah ini',
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: Row(
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 18,
                color: _orangeDark,
              ),
              const SizedBox(width: 6),
              Text(
                '${provider.results.length} UMKM ditemukan',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: _orangeDark,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 16),
            itemCount: provider.results.length,
            itemBuilder: (context, index) {
              final umkm = provider.results[index];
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
