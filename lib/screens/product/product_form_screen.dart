import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../models/product.dart';
import '../../providers/product_provider.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  final Product? product;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _promoPriceController = TextEditingController();
  final _imagePicker = ImagePicker();

  Product? _product;
  String? _imageUrl;
  XFile? _selectedImage;
  Uint8List? _selectedImageBytes;
  bool _isKhas = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    // Ambil produk edit dari route, constructor, atau handoff provider.
    final routeArgument = ModalRoute.of(context)?.settings.arguments;
    final provider = context.read<ProductProvider>();
    _product =
        widget.product ??
        (routeArgument is Product ? routeArgument : provider.productToEdit);
    // Bersihkan handoff dan isi field dengan data produk jika mode edit.
    provider.productToEdit = null;
    _nameController.text = _product?.name ?? '';
    _priceController.text = _product?.price.toString() ?? '';
    _promoPriceController.text = _product?.promoPrice?.toString() ?? '';
    _imageUrl = _product?.imageUrl;
    _isKhas = _product?.isKhas ?? false;
  }

  @override
  void dispose() {
    // Lepaskan controller ketika screen form ditutup.
    _nameController.dispose();
    _priceController.dispose();
    _promoPriceController.dispose();
    super.dispose();
  }

  // Pilih foto dari kamera atau galeri lalu tampilkan pratinjaunya.
  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      // Simpan file terpilih dan byte gambar untuk pratinjau.
      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      // Tampilkan kegagalan pemilihan foto kepada pengguna.
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memilih foto: $e')));
    }
  }

  // Pastikan harga asli diisi sebagai angka positif.
  String? _validatePrice(String? value) {
    final price = int.tryParse(value?.trim() ?? '');
    if (value == null || value.trim().isEmpty) {
      return 'Harga wajib diisi';
    }
    if (price == null) return 'Harga harus berupa angka';
    if (price <= 0) return 'Harga harus lebih dari 0';
    return null;
  }

  // Harga promo boleh kosong, tetapi jika diisi harus angka positif di bawah harga asli.
  String? _validatePromoPrice(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final promoPrice = int.tryParse(value.trim());
    if (promoPrice == null) return 'Harga promo harus berupa angka';
    if (promoPrice <= 0) return 'Harga promo harus lebih dari 0';

    final price = int.tryParse(_priceController.text.trim());
    if (price == null || promoPrice >= price) {
      return 'Harga promo harus lebih rendah dari harga asli';
    }
    return null;
  }

  // Validasi field, bentuk Product, lalu minta provider menyimpannya.
  Future<void> _saveProduct() async {
    // Hentikan penyimpanan jika ada field yang tidak valid.
    if (!_formKey.currentState!.validate()) return;

    // Ambil state UMKM dan aksi simpan dari provider.
    final provider = context.read<ProductProvider>();
    final umkm = provider.myUmkm;
    if (_product == null && umkm == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Anda belum memiliki UMKM')));
      return;
    }

    // Pertahankan identitas dan URL lama saat mengedit produk.
    final product = Product(
      id: _product?.id ?? '',
      umkmId: _product?.umkmId ?? umkm!.id,
      umkmName: _product?.umkmName ?? umkm!.name,
      name: _nameController.text.trim(),
      price: int.parse(_priceController.text.trim()),
      promoPrice: _promoPriceController.text.trim().isEmpty
          ? null
          : int.parse(_promoPriceController.text.trim()),
      imageUrl: _imageUrl,
      isKhas: _isKhas,
    );

    // Provider mengunggah foto (jika ada) dan memilih create atau update.
    final saved = await provider.saveProduct(
      product,
      imagePath: _selectedImage?.path,
    );
    if (!mounted) return;

    if (saved) {
      // Beri tahu daftar barang bahwa penyimpanan berhasil.
      Navigator.pop(context, true);
    } else {
      // Tampilkan pesan gagal yang disimpan provider.
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Barang gagal disimpan'),
        ),
      );
    }
  }

  // Tampilkan foto baru, foto tersimpan, atau ikon pengganti.
  Widget _buildImagePreview() {
    if (_selectedImageBytes != null) {
      return Image.memory(
        _selectedImageBytes!,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
      );
    }
    if (_imageUrl != null) {
      return Image.network(
        _imageUrl!,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => const SizedBox(
          height: 190,
          child: Center(child: Icon(Icons.broken_image_outlined, size: 48)),
        ),
      );
    }
    return const SizedBox(
      height: 190,
      child: Center(child: Icon(Icons.image_outlined, size: 48)),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Dengarkan loading provider untuk menonaktifkan aksi selama penyimpanan.
    final provider = context.watch<ProductProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_product == null ? 'Tambah Barang' : 'Edit Barang'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: ColoredBox(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
                OutlinedButton.icon(
                  onPressed: provider.isLoading
                      ? null
                      : () => _pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Galeri'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nama barang',
                border: OutlineInputBorder(),
              ),
              textCapitalization: TextCapitalization.words,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Nama barang wajib diisi'
                  : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              decoration: const InputDecoration(
                labelText: 'Harga asli (Rp)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: _validatePrice,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _promoPriceController,
              decoration: const InputDecoration(
                labelText: 'Harga promo (opsional)',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.number,
              validator: _validatePromoPrice,
            ),
            const SizedBox(height: 8),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Tandai sebagai barang khas'),
              value: _isKhas,
              // Perubahan centang memperbarui state barang khas.
              onChanged: provider.isLoading
                  ? null
                  : (value) => setState(() => _isKhas = value ?? false),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                onPressed: provider.isLoading ? null : _saveProduct,
                child: provider.isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Simpan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
