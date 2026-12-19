import 'dart:async';

import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

import '../core/app_constants.dart';
import '../core/app_exception.dart';

class LocationService {
  Future<String> getCurrentRegency() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw AppException(
        'Layanan lokasi tidak aktif. Aktifkan GPS lalu coba lagi.',
      );
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      throw AppException(
        'Izin lokasi ditolak. Izinkan akses lokasi lalu coba lagi.',
      );
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
    } on LocationServiceDisabledException {
      throw AppException(
        'Layanan lokasi tidak aktif. Aktifkan GPS lalu coba lagi.',
      );
    } on PermissionDeniedException {
      throw AppException(
        'Izin lokasi ditolak. Izinkan akses lokasi lalu coba lagi.',
      );
    } on TimeoutException {
      throw AppException('Waktu mendapatkan lokasi habis. Coba lagi.');
    }

    final placemarks = await Geocoding().placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    final prefixPattern = RegExp(
      r'^(Kabupaten|Kota|Regency|City)\s+',
      caseSensitive: false,
    );

    for (final placemark in placemarks) {
      final names = [
        placemark.subAdministrativeArea,
        placemark.locality,
        placemark.name,
        placemark.subLocality,
        placemark.administrativeArea,
      ];
      for (final name in names) {
        if (name == null || name.trim().isEmpty) continue;

        final normalizedName = name
            .trim()
            .replaceFirst(prefixPattern, '')
            .trim();
        for (final regency in AppConstants.regencies) {
          if (regency.toLowerCase() == normalizedName.toLowerCase()) {
            return regency;
          }
        }
      }
    }

    throw AppException(
      'Lokasi Anda berada di luar kabupaten/kota yang didukung.',
    );
  }
}
