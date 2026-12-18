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
  bool _isInitialLoad = true;

  @override
  void initState() {
    super.initState();
    // Muat barang setelah frame pertama agar Provider aman diakses.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadProducts();
    });
  }

  // Minta provider memuat ulang barang dan selesaikan indikator awal.
  Future<void> _loadProducts() async {
    await context.read<ProductProvider>().loadProducts();
    if (mounted && _isInitialLoad) {
      // Ubah state lokal setelah pemuatan pertama selesai.
      setState(() => _isInitialLoad = false);
    }
  }

  // Buka form tambah/edit dan segarkan daftar setelah form berhasil.
  Future<void> _openProductForm(Product? product) async {
    final provider = context.read<ProductProvider>();
    // Simpan pilihan untuk fallback karena route utama belum meneruskan argumen.
    provider.productToEdit = product;

    final changed = await Navigator.pushNamed<bool>(
      context,
      AppRoutes.productForm,
      arguments: product,
    );

    if (!mounted) return;
    // Bersihkan data handoff agar tidak terbawa ke form berikutnya.
    provider.productToEdit = null;
    if (changed == true) {
      await _loadProducts();
    }
  }

  // Minta konfirmasi sebelum memanggil aksi hapus pada provider.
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

    // Provider menghapus barang dan menyimpan pesan jika terjadi kegagalan.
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
    // Dengarkan perubahan data dan status dari provider.
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Barang')),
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
                child: ListTile(
                  leading: product.imageUrl == null
                      ? const SizedBox(
                          width: 48,
                          height: 48,
                          child: Icon(Icons.image_outlined),
                        )
                      : Image.network(
                          product.imageUrl!,
                          width: 48,
                          height: 48,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) =>
                              const SizedBox(
                                width: 48,
                                height: 48,
                                child: Icon(Icons.broken_image_outlined),
                              ),
                        ),
                  title: Text(product.name),
                  subtitle: Text(
                    product.promoPrice == null
                        ? 'Rp${product.price}'
                        : 'Rp${product.promoPrice} (promo) · '
                              'Harga asli Rp${product.price}',
                  ),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(
                        tooltip: 'Edit barang',
                        onPressed: () => _openProductForm(product),
                        icon: const Icon(Icons.edit_outlined),
                      ),
                      IconButton(
                        tooltip: 'Hapus barang',
                        onPressed: () => _confirmDelete(product),
                        icon: const Icon(Icons.delete_outline),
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
              onPressed: () => _openProductForm(null),
              tooltip: 'Tambah barang',
              child: const Icon(Icons.add),
            ),
    );
  }
}
