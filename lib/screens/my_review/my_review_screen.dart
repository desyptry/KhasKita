import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/review.dart';
import '../../providers/my_review_provider.dart';
import '../../widgets/state_views.dart';

class MyReviewScreen extends StatefulWidget {
  const MyReviewScreen({super.key});

  @override
  State<MyReviewScreen> createState() => _MyReviewScreenState();
}

class _MyReviewScreenState extends State<MyReviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<MyReviewProvider>().loadMyReviews();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MyReviewProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Review Saya')),
      body: _buildContent(provider),
    );
  }

  Widget _buildContent(MyReviewProvider provider) {
    if (provider.isLoading) return const LoadingView();
    if (provider.errorMessage != null) {
      return ErrorView(
        message: provider.errorMessage!,
        onRetry: provider.loadMyReviews,
      );
    }
    if (provider.reviews.isEmpty) {
      return const EmptyView(message: 'Belum ada review');
    }

    return ListView.builder(
      itemCount: provider.reviews.length,
      itemBuilder: (context, index) {
        final review = provider.reviews[index];
        return _ReviewTile(review: review);
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final Review review;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(review.umkmName),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(review.comment),
              const SizedBox(height: 8),
              Text(_formatDate(review.createdAt)),
            ],
          ),
        ),
        trailing: Text('${review.rating}/5 ★'),
        isThreeLine: true,
      ),
    );
  }

  String _formatDate(DateTime date) {
    final localDate = date.toLocal();
    final day = localDate.day.toString().padLeft(2, '0');
    final month = localDate.month.toString().padLeft(2, '0');
    return '$day/$month/${localDate.year}';
  }
}
