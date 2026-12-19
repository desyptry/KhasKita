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
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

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

    final routeArgument = ModalRoute.of(context)?.settings.arguments;
    final provider = context.read<ProductProvider>();
    _product =
        widget.product ??
        (routeArgument is Product ? routeArgument : provider.productToEdit);
    provider.productToEdit = null;
    _nameController.text = _product?.name ?? '';
    _priceController.text = _product?.price.toString() ?? '';
    _promoPriceController.text = _product?.promoPrice?.toString() ?? '';
    _imageUrl = _product?.imageUrl;
    _isKhas = _product?.isKhas ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _promoPriceController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final image = await _imagePicker.pickImage(
        source: source,
        imageQuality: 85,
      );
      if (image == null) return;

      final bytes = await image.readAsBytes();
      if (!mounted) return;
      setState(() {
        _selectedImage = image;
        _selectedImageBytes = bytes;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Gagal memilih foto: $e')));
    }
  }

  String? _validatePrice(String? value) {
    final price = int.tryParse(value?.trim() ?? '');
    if (value == null || value.trim().isEmpty) {
      return 'Harga wajib diisi';
    }
    if (price == null) return 'Harga harus berupa angka';
    if (price <= 0) return 'Harga harus lebih dari 0';
    return null;
  }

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

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    final provider = context.read<ProductProvider>();
    final umkm = provider.myUmkm;
    if (_product == null && umkm == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Anda belum memiliki UMKM')));
      return;
    }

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

    final saved = await provider.saveProduct(
      product,
      imagePath: _selectedImage?.path,
    );
    if (!mounted) return;

    if (saved) {
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.errorMessage ?? 'Barang gagal disimpan'),
        ),
      );
    }
  }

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
          child: Center(
            child: Icon(
              Icons.broken_image_outlined,
              size: 48,
              color: _orangeDark,
            ),
          ),
        ),
      );
    }
    return const SizedBox(
      height: 190,
      child: Center(
        child: Icon(Icons.image_outlined, size: 48, color: _orangeDark),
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
        title: Text(
          _product == null ? 'Tambah Barang' : 'Edit Barang',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: ColoredBox(
                color: const Color(0xFFFFE0B2),
                child: _buildImagePreview(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _orangeDark,
                    side: const BorderSide(color: _orangeDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: provider.isLoading
                      ? null
                      : () => _pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt_outlined),
                  label: const Text('Kamera'),
                ),
                OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: _orangeDark,
                    side: const BorderSide(color: _orangeDark),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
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
                prefixIcon: Icon(Icons.label_outline),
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
                prefixIcon: Icon(Icons.payments_outlined),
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
                prefixIcon: Icon(Icons.local_offer_outlined),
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
              activeColor: _orange,
              onChanged: provider.isLoading
                  ? null
                  : (value) => setState(() => _isKhas = value ?? false),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 48,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: provider.isLoading ? null : _saveProduct,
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
                        'Simpan',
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
    );
  }
}
