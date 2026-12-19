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
      appBar: AppBar(title: const Text('Filter')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              key: const Key('filter-address'),
              controller: _addressController,
              decoration: const InputDecoration(
                labelText: 'Alamat',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('filter-menu'),
              controller: _menuController,
              decoration: const InputDecoration(
                labelText: 'Nama menu',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<double>(
              key: const Key('filter-rating'),
              initialValue: _minRating,
              decoration: const InputDecoration(
                labelText: 'Rating minimum',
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
            const SizedBox(height: 16),
            DropdownButtonFormField<String?>(
              key: const Key('filter-category'),
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Kategori UMKM',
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
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    key: const Key('filter-min-price'),
                    controller: _minPriceController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _applyFilter,
              child: const Text('Terapkan filter'),
            ),
            TextButton.icon(
              onPressed: _resetFilter,
              icon: const Icon(Icons.restart_alt),
              label: const Text('Reset filter'),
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
