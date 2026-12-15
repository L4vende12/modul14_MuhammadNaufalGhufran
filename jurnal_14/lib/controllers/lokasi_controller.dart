import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';

import '../models/lokasi_model.dart';
import '../services/lokasi_service.dart';

class LokasiController extends ChangeNotifier {
  final LokasiService _lokasiService = LokasiService();

  final List<LokasiModel> _daftarLokasi = [];
  bool _isLoading = false;

  List<LokasiModel> get daftarLokasi => _daftarLokasi;
  bool get isLoading => _isLoading;

  // Menambahkan objek LokasiModel ke dalam list dan memperbarui UI
  void tambahLokasi(LokasiModel lokasi) {
    _daftarLokasi.add(lokasi);
    notifyListeners();
  }

  // Membuat objek LokasiModel dari titik koordinat yang diklik di peta
  Future<LokasiModel> prosesTitikPeta(LatLng point) async {
    _isLoading = true;
    notifyListeners();

    final String alamat = await _lokasiService.getAddressFromCoordinates(point);

    _isLoading = false;
    notifyListeners();

    return LokasiModel(
      address: alamat,
      latitude: point.latitude,
      longitude: point.longitude,
    );
  }

  // Mengambil posisi user saat ini lewat service
  Future<LatLng?> ambilPosisiSekarang() async {
    return await _lokasiService.getCurrentLocation();
  }
}
