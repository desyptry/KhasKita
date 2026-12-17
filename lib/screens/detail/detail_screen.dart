import 'package:flutter/material.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.umkmId});
  final String umkmId;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detail UMKM')),
      body: Center(child: Text('Detail UMKM: $umkmId (T12)')),
    );
  }
}
