import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../widgets/state_views.dart';

class ProductListScreen extends StatefulWidget {
  const ProductListScreen({super.key});

  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadProducts();
    });
  }

  Future<void> _loadProducts() async {
    await context.read<ProductProvider>().loadProducts();
    if (mounted && _isInitialLoad) {
      setState(() => _isInitialLoad = false);
    }
  }

  Future<void> _openProductForm(Product? product) async {
    final provider = context.read<ProductProvider>();
    provider.productToEdit = product;

    final changed = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.productForm,
      arguments: product,
    );

    if (!mounted) return;
    provider.productToEdit = null;
    if (changed == true) {
      await _loadProducts();
    }
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus barang?'),
        content: Text('Barang "${product.name}" akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final deleted = await context.read<ProductProvider>().deleteProduct(
      product.id,
    );
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          deleted
              ? 'Barang berhasil dihapus'
              : context.read<ProductProvider>().errorMessage ??
                    'Barang gagal dihapus',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Kelola Barang',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Builder(
        builder: (context) {
          if (_isInitialLoad || provider.isLoading) {
            return const LoadingView();
          }
          if (provider.errorMessage != null) {
            return ErrorView(
              message: provider.errorMessage!,
              onRetry: _loadProducts,
            );
          }
          if (provider.myUmkm == null) {
            return const EmptyView(message: 'Anda belum memiliki UMKM');
          }
          if (provider.products.isEmpty) {
            return const EmptyView(message: 'Belum ada barang');
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: provider.products.length,
            separatorBuilder: (context, index) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final product = provider.products[index];
              return Card(
                elevation: 2,
                shadowColor: const Color(0x33F57C00),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: ListTile(
                  leading: product.imageUrl == null
                      ? Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFE0B2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.image_outlined,
                            color: _orangeDark,
                          ),
                        )
                      : ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            product.imageUrl!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFFFE0B2),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.broken_image_outlined,
                                    color: _orangeDark,
                                  ),
                                ),
                          ),
                        ),
                  title: Text(
                    product.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text(
                    product.promoPrice == null
                        ? 'Rp${product.price}'
                        : 'Rp${product.promoPrice} (promo) · '
                              'Harga asli Rp${product.price}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'Edit barang',
                        onPressed: () => _openProductForm(product),
                        icon: const Icon(Icons.edit_outlined),
                        color: _orangeDark,
                      ),
                      IconButton(
                        tooltip: 'Hapus barang',
                        onPressed: () => _confirmDelete(product),
                        icon: const Icon(Icons.delete_outline),
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton:
          provider.myUmkm == null ||
              provider.isLoading ||
              provider.errorMessage != null
          ? null
          : FloatingActionButton(
              backgroundColor: _orange,
              foregroundColor: Colors.white,
              onPressed: () => _openProductForm(null),
              tooltip: 'Tambah barang',
              child: const Icon(Icons.add),
            ),
    );
  }
}
