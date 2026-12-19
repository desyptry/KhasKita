import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_routes.dart';
import '../../models/review.dart';
import '../../models/umkm.dart';
import '../../providers/dashboard_provider.dart';
import '../../widgets/state_views.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => context.read<DashboardProvider>().loadDashboard(),
    );
  }

  Future<void> _openUmkmForm(Umkm? umkm) async {
    final result = await Navigator.pushNamed(
      context,
      AppRoutes.umkmForm,
      arguments: umkm,
    );
    if (!mounted) return;
    if (result == true) {
      context.read<DashboardProvider>().loadDashboard();
    }
  }

  @override
  Widget build(BuildContext context) {
    final dashboard = context.watch<DashboardProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        // actions: [
        //   if (!dashboard.isLoading && dashboard.myUmkm != null)
        //     IconButton(
        //       tooltip: 'Ubah UMKM',
        //       icon: const Icon(Icons.edit),
        //       onPressed: () => _openUmkmForm(dashboard.myUmkm),
        //     ),
        // ],
      ),
      body: _buildBody(dashboard),
    );
  }

  Widget _buildBody(DashboardProvider dashboard) {
    if (dashboard.isLoading) return const LoadingView();
    if (dashboard.errorMessage != null) {
      return ErrorView(
        message: dashboard.errorMessage!,
        onRetry: dashboard.loadDashboard,
      );
    }

    final umkm = dashboard.myUmkm;
    if (umkm == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.storefront_outlined,
                size: 64,
                color: Colors.grey,
              ),
              const SizedBox(height: 16),
              const Text(
                'Anda belum memiliki data UMKM.\nBuat profil UMKM untuk mulai berpromosi.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: () => _openUmkmForm(null),
                icon: const Icon(Icons.add_business),
                label: const Text('Buat UMKM'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: dashboard.loadDashboard,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          umkm.name,
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                      ),
                      Chip(label: Text(umkm.category)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text('${umkm.regency} • ${umkm.address}'),
                  if (umkm.description.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Text(umkm.description),
                  ],
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _openUmkmForm(umkm),
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Kelola UMKM'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 36),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Rating Rata-rata: ${umkm.avgRating.toStringAsFixed(1)}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${umkm.reviewCount} total review',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Daftar Review (${dashboard.reviews.length})',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (dashboard.reviews.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Belum ada review untuk UMKM Anda'),
              ),
            )
          else
            for (final review in dashboard.reviews)
              _DashboardReviewTile(review: review),
        ],
      ),
    );
  }
}

class _DashboardReviewTile extends StatelessWidget {
  const _DashboardReviewTile({required this.review});
  final Review review;

  @override
  Widget build(BuildContext context) {
    final date =
        '${review.createdAt.day.toString().padLeft(2, '0')}/${review.createdAt.month.toString().padLeft(2, '0')}/${review.createdAt.year}';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    review.userName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Text(date, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                for (var i = 1; i <= 5; i++)
                  Icon(
                    i <= review.rating ? Icons.star : Icons.star_border,
                    size: 16,
                    color: Colors.amber,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(review.comment),
          ],
        ),
      ),
    );
  }
}
