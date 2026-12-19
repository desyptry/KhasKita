import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../models/search_filter.dart';
import '../../providers/search_provider.dart';

class FilterScreen extends StatefulWidget {
  const FilterScreen({super.key});

  @override
  State<FilterScreen> createState() => _FilterScreenState();
}

class _FilterScreenState extends State<FilterScreen> {
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _addressController;
  late final TextEditingController _menuController;
  late final TextEditingController _minPriceController;
  late final TextEditingController _maxPriceController;
  double? _minRating;
  String? _category;

  @override
  void initState() {
    super.initState();
    final filter = context.read<SearchProvider>().filter;
    _addressController = TextEditingController(text: filter.address ?? '');
    _menuController = TextEditingController(text: filter.menu ?? '');
    _minPriceController = TextEditingController(
      text: filter.minPrice?.toString() ?? '',
    );
    _maxPriceController = TextEditingController(
      text: filter.maxPrice?.toString() ?? '',
    );
    _minRating = filter.minRating;
    _category = context.read<SearchProvider>().category;
  }

  @override
  void dispose() {
    _addressController.dispose();
    _menuController.dispose();
    _minPriceController.dispose();
    _maxPriceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Filter',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _FilterSection(
              icon: Icons.place_outlined,
              title: 'Lokasi & Menu',
              children: [
                TextFormField(
                  key: const Key('filter-address'),
                  controller: _addressController,
                  decoration: const InputDecoration(
                    labelText: 'Alamat',
                    prefixIcon: Icon(Icons.place_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  key: const Key('filter-menu'),
                  controller: _menuController,
                  decoration: const InputDecoration(
                    labelText: 'Nama menu',
                    prefixIcon: Icon(Icons.restaurant_menu_outlined),
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _FilterSection(
              icon: Icons.star_outline_rounded,
              title: 'Rating & Kategori',
              children: [
                DropdownButtonFormField<double>(
                  key: const Key('filter-rating'),
                  initialValue: _minRating,
                  decoration: const InputDecoration(
                    labelText: 'Rating minimum',
                    prefixIcon: Icon(Icons.star_outline_rounded),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    for (final rating in [1, 2, 3, 4, 5])
                      DropdownMenuItem(
                        value: rating.toDouble(),
                        child: Text('${rating.toStringAsFixed(1)}+'),
                      ),
                  ],
                  onChanged: (rating) => setState(() => _minRating = rating),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String?>(
                  key: const Key('filter-category'),
                  initialValue: _category,
                  decoration: const InputDecoration(
                    labelText: 'Kategori UMKM',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text('Semua kategori'),
                    ),
                    for (final category in AppConstants.categories)
                      DropdownMenuItem<String?>(
                        value: category,
                        child: Text(category),
                      ),
                  ],
                  onChanged: (category) => setState(() => _category = category),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _FilterSection(
              icon: Icons.payments_outlined,
              title: 'Rentang Harga',
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        key: const Key('filter-min-price'),
                        controller: _minPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Harga minimum',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        key: const Key('filter-max-price'),
                        controller: _maxPriceController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        validator: _validatePriceRange,
                        decoration: const InputDecoration(
                          labelText: 'Harga maksimum',
                          prefixText: 'Rp ',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: _orange,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _applyFilter,
                icon: const Icon(Icons.check),
                label: const Text(
                  'Terapkan filter',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _resetFilter,
              icon: const Icon(Icons.restart_alt, color: _orangeDark),
              label: const Text(
                'Reset filter',
                style: TextStyle(color: _orangeDark),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _validatePriceRange(String? value) {
    final minPrice = int.tryParse(_minPriceController.text);
    final maxPrice = int.tryParse(value ?? '');
    if (minPrice != null && maxPrice != null && minPrice > maxPrice) {
      return 'Harga maksimum harus sama atau lebih besar';
    }
    return null;
  }

  void _applyFilter() {
    if (!_formKey.currentState!.validate()) return;

    context.read<SearchProvider>().setCategoryFilter(_category);
    Navigator.pop(
      context,
      SearchFilter(
        address: _optionalText(_addressController.text),
        menu: _optionalText(_menuController.text),
        minRating: _minRating,
        minPrice: int.tryParse(_minPriceController.text),
        maxPrice: int.tryParse(_maxPriceController.text),
      ),
    );
  }

  void _resetFilter() {
    context.read<SearchProvider>().setCategoryFilter(null);
    Navigator.pop(context, const SearchFilter());
  }

  String? _optionalText(String text) {
    final value = text.trim();
    return value.isEmpty ? null : value;
  }
}

class _FilterSection extends StatelessWidget {
  const _FilterSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  final IconData icon;
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shadowColor: const Color(0x33F57C00),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20, color: const Color(0xFFF57C00)),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFFE65100),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}
