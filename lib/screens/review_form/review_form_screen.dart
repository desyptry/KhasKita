import 'package:flutter/material.dart';

class ReviewFormScreen extends StatelessWidget {
  const ReviewFormScreen({super.key, required this.umkmId});
  final String umkmId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Form Review')),
      body: Center(child: Text('Form Review untuk $umkmId (T17)')),
    );
  }
}
