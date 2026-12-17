class LocationService {
  // Versi T00 masih dummy; B menggantinya dengan GPS asli.
  // Hasil: salah satu AppConstants.regencies.
  // Lempar AppException jika GPS mati, izin ditolak, atau di luar daftar.
  Future<String> getCurrentRegency() async => 'Buleleng';
}
