import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../models/umkm.dart';
import '../../providers/auth_provider.dart';
import '../../providers/dashboard_provider.dart';

class UmkmFormScreen extends StatefulWidget {
  const UmkmFormScreen({super.key});

  @override
  State<UmkmFormScreen> createState() => _UmkmFormScreenState();
}

class _UmkmFormScreenState extends State<UmkmFormScreen> {
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  String? _category;
  String? _regency;
  Umkm? _existingUmkm;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    final umkm = args is Umkm ? args : context.read<DashboardProvider>().myUmkm;
    if (umkm != null) {
      _existingUmkm = umkm;
      _nameCtrl.text = umkm.name;
      _descCtrl.text = umkm.description;
      _addressCtrl.text = umkm.address;
      if (AppConstants.categories.contains(umkm.category)) {
        _category = umkm.category;
      }
      if (AppConstants.regencies.contains(umkm.regency)) {
        _regency = umkm.regency;
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final dashboard = context.read<DashboardProvider>();
    final userId = context.read<AuthProvider>().user?.id ?? '';

    final umkm = Umkm(
      id: _existingUmkm?.id ?? '',
      ownerId: _existingUmkm?.ownerId ?? userId,
      name: _nameCtrl.text.trim(),
      category: _category!,
      description: _descCtrl.text.trim(),
      address: _addressCtrl.text.trim(),
      regency: _regency!,
      avgRating: _existingUmkm?.avgRating ?? 0.0,
      reviewCount: _existingUmkm?.reviewCount ?? 0,
      products: _existingUmkm?.products ?? const [],
    );

    final ok = await dashboard.saveUmkm(umkm);
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      final msg = dashboard.errorMessage ?? 'Gagal menyimpan UMKM';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  Future<void> _confirmDelete() async {
    final existing = _existingUmkm;
    if (existing == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus UMKM'),
        content: Text(
          'Yakin ingin menghapus UMKM "${existing.name}"? '
          'Data barang dan review terkait juga akan terhapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    final dashboard = context.read<DashboardProvider>();
    final ok = await dashboard.deleteUmkm();
    if (!mounted) return;
    if (ok) {
      Navigator.pop(context, true);
    } else {
      final msg = dashboard.errorMessage ?? 'Gagal menghapus UMKM';
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<DashboardProvider>().isLoading;
    final isEdit = _existingUmkm != null;

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: Text(
          isEdit ? 'Ubah UMKM' : 'Buat UMKM',
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Ikon medium representatif
                  Container(
                    width: 84,
                    height: 84,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: Color(0xFFFFE0B2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isEdit ? Icons.edit_rounded : Icons.add_business_rounded,
                      size: 40,
                      color: _orangeDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isEdit ? 'Perbarui informasi UMKM' : 'Daftarkan UMKM Anda',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _orangeDark,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Card(
                    elevation: 2,
                    shadowColor: const Color(0x33F57C00),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Nama UMKM',
                              prefixIcon: Icon(Icons.storefront_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Nama UMKM wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _category,
                            decoration: const InputDecoration(
                              labelText: 'Kategori',
                              prefixIcon: Icon(Icons.category_outlined),
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              for (final c in AppConstants.categories)
                                DropdownMenuItem(value: c, child: Text(c)),
                            ],
                            onChanged: isLoading
                                ? null
                                : (val) => setState(() => _category = val),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Kategori wajib dipilih'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          DropdownButtonFormField<String>(
                            initialValue: _regency,
                            decoration: const InputDecoration(
                              labelText: 'Kabupaten / Kota',
                              prefixIcon: Icon(Icons.location_on_outlined),
                              border: OutlineInputBorder(),
                            ),
                            items: [
                              for (final r in AppConstants.regencies)
                                DropdownMenuItem(value: r, child: Text(r)),
                            ],
                            onChanged: isLoading
                                ? null
                                : (val) => setState(() => _regency = val),
                            validator: (v) => (v == null || v.isEmpty)
                                ? 'Kabupaten/kota wajib dipilih'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _addressCtrl,
                            maxLines: 2,
                            decoration: const InputDecoration(
                              labelText: 'Alamat',
                              prefixIcon: Icon(Icons.place_outlined),
                              border: OutlineInputBorder(),
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Alamat wajib diisi'
                                : null,
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _descCtrl,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              labelText: 'Deskripsi',
                              prefixIcon: Icon(Icons.description_outlined),
                              border: OutlineInputBorder(),
                              alignLabelWithHint: true,
                            ),
                            validator: (v) => (v == null || v.trim().isEmpty)
                                ? 'Deskripsi wajib diisi'
                                : null,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _orange,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: isLoading ? null : _save,
                      child: isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : Text(
                              isEdit ? 'Simpan Perubahan' : 'Simpan UMKM',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                    ),
                  ),

                  if (isEdit) ...[
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.red,
                          side: const BorderSide(color: Colors.red),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        onPressed: isLoading ? null : _confirmDelete,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text(
                          'Hapus UMKM',
                          style: TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
