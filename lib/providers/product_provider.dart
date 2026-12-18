import 'package:flutter/material.dart';

import '../core/app_exception.dart';
import '../models/product.dart';
import '../models/umkm.dart';
import '../repositories/product_repository.dart';
import '../repositories/umkm_repository.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._umkmRepo, this._productRepo);
  final UmkmRepository _umkmRepo;
  final ProductRepository _productRepo;

  bool isLoading = false;
  String? errorMessage;
  Umkm? myUmkm;
  List<Product> products = [];
  Product? productToEdit;

  // Memuat data UMKM pemilik terlebih dahulu, lalu mengambil barang miliknya.
  Future<void> loadProducts() async {
    // Beri tahu screen bahwa pemuatan dimulai dan hapus error sebelumnya.
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Gunakan kontrak repository untuk mengambil UMKM dan daftar barangnya.
      myUmkm = await _umkmRepo.getMyUmkm();
      products = myUmkm == null
          ? []
          : await _productRepo.getProductsByUmkm(myUmkm!.id);
    } catch (e) {
      // Simpan pesan agar screen dapat menampilkan keadaan gagal.
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
    }

    // Selesaikan pemuatan dan perbarui tampilan dengan hasil terbaru.
    isLoading = false;
    notifyListeners();
  }

  // Simpan barang baru atau perubahan barang melalui repository.
  Future<bool> saveProduct(Product product, {String? imagePath}) async {
    // Aktifkan indikator proses dan bersihkan pesan gagal sebelumnya.
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      // Unggah foto baru jika dipilih; selain itu pertahankan URL yang ada.
      final imageUrl = imagePath == null
          ? product.imageUrl
          : await _productRepo.uploadProductImage(imagePath);
      final productToSave = Product(
        id: product.id,
        umkmId: product.umkmId,
        umkmName: product.umkmName,
        name: product.name,
        price: product.price,
        promoPrice: product.promoPrice,
        imageUrl: imageUrl,
        isKhas: product.isKhas,
      );

      // ID kosong menandakan barang baru, selain itu lakukan pembaruan.
      if (product.id.isEmpty) {
        await _productRepo.createProduct(productToSave);
      } else {
        await _productRepo.updateProduct(productToSave);
      }
      return true;
    } catch (e) {
      // Kembalikan pesan repository atau pesan umum untuk kegagalan lain.
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
      return false;
    } finally {
      // Akhiri proses dan beri tahu screen untuk memperbarui tombol.
      isLoading = false;
      notifyListeners();
    }
  }

  // Hapus barang di repository lalu keluarkan dari daftar yang sedang tampil.
  Future<bool> deleteProduct(String productId) async {
    // Tampilkan state proses dan kosongkan error lama.
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _productRepo.deleteProduct(productId);
      // Perbarui daftar lokal setelah penghapusan berhasil.
      products.removeWhere((product) => product.id == productId);
      return true;
    } catch (e) {
      // Simpan pesan gagal agar screen dapat memberi umpan balik.
      errorMessage = e is AppException ? e.message : 'Terjadi kesalahan';
      return false;
    } finally {
      // Selalu akhiri state loading, baik berhasil maupun gagal.
      isLoading = false;
      notifyListeners();
    }
  }
}
