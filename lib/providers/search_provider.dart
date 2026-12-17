import 'package:flutter/material.dart';
import '../models/search_filter.dart';
import '../models/umkm.dart';
import '../repositories/umkm_repository.dart';

class SearchProvider extends ChangeNotifier {
  SearchProvider(this._repo);
  final UmkmRepository _repo;

  bool isLoading = false;
  String? errorMessage;
  String regency = 'Buleleng';
  SearchFilter filter = const SearchFilter();
  List<Umkm> results = [];

  Future<void> loadInitial() async {}

  Future<void> search(String newRegency) async {}

  Future<void> applyFilter(SearchFilter newFilter) async {}
}
