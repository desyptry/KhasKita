import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_constants.dart';
import '../../core/app_routes.dart';
import '../../providers/home_provider.dart';
import '../../widgets/state_views.dart';
import '../../widgets/umkm_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _orange = Color(0xFFF57C00);
  static const _orangeDark = Color(0xFFE65100);
  static const _cream = Color(0xFFFFF8F0);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<HomeProvider>().loadHome();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<HomeProvider>();

    return Scaffold(
      backgroundColor: _cream,
      appBar: AppBar(
        backgroundColor: _orange,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Beranda',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: _orange,
            padding: const EdgeInsets.fromLTRB(
              12,
              0,
              12,
              10,
            ), // lebih tipis dari 16
            child: Card(
              margin: EdgeInsets.zero,
              elevation: 2,
              shadowColor: const Color(0x33F57C00),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ), // sebelumnya 12 + vertical 12
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Kabupaten/kota',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                    prefixIconConstraints: BoxConstraints(
                      minWidth: 36,
                      minHeight: 36,
                    ),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      isDense: true,
                      value: provider.regency,
                      items: AppConstants.regencies
                          .map(
                            (regency) => DropdownMenuItem(
                              value: regency,
                              child: Text(regency),
                            ),
                          )
                          .toList(),
                      onChanged: provider.isLoading
                          ? null
                          : (regency) {
                              if (regency != null) {
                                unawaited(
                                  context.read<HomeProvider>().changeRegency(
                                    regency,
                                  ),
                                );
                              }
                            },
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(child: _buildContent(context, provider)),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context, HomeProvider provider) {
    if (provider.isLoading) return const LoadingView();
    if (provider.errorMessage != null) {
      return ErrorView(
        message: provider.errorMessage!,
        onRetry: () => provider.loadHome(),
      );
    }
    if (provider.recommended.isEmpty && provider.promos.isEmpty) {
      return EmptyView(
        message: 'Belum ada rekomendasi atau promo di ${provider.regency}.',
      );
    }

    return ListView(
      padding: const EdgeInsets.only(bottom: 16),
      children: [
        if (provider.recommended.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
            child: _SectionTitle(
              icon: Icons.storefront_outlined,
              title: 'Rekomendasi UMKM',
            ),
          ),
          for (final umkm in provider.recommended)
            UmkmCard(
              umkm: umkm,
              onTap: () => Navigator.pushNamed(
                context,
                AppRoutes.umkmDetail,
                arguments: umkm.id,
              ),
            ),
        ],
        if (provider.promos.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
            child: _SectionTitle(
              icon: Icons.local_offer_outlined,
              title: 'Promo',
            ),
          ),
          for (final product in provider.promos)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE0B2),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.local_offer_outlined,
                    color: _orangeDark,
                  ),
                ),
                title: Text(
                  product.name,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  '${product.umkmName}\n'
                  'Rp ${product.price} → Rp ${product.promoPrice}',
                ),
                isThreeLine: true,
              ),
            ),
        ],
      ],
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFFF57C00), size: 20),
        const SizedBox(width: 6),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Color(0xFFE65100),
          ),
        ),
      ],
    );
  }
}
