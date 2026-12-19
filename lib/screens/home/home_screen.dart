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
      appBar: AppBar(title: const Text('Beranda')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: InputDecorator(
              decoration: const InputDecoration(
                labelText: 'Kabupaten/kota',
                border: OutlineInputBorder(),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  isExpanded: true,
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
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Rekomendasi UMKM',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Text(
              'Promo',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          for (final product in provider.promos)
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: ListTile(
                leading: const Icon(Icons.local_offer_outlined),
                title: Text(product.name),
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
