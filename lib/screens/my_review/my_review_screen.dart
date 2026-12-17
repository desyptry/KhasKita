import 'package:flutter/material.dart';

class MyReviewScreen extends StatelessWidget {
  const MyReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Review Saya')),
      body: const Center(child: Text('Review Saya (T07)')),
    );
  }
}
