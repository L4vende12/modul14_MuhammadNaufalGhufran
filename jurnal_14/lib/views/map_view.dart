import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../controllers/lokasi_controller.dart';
import '../models/lokasi_model.dart';

class MapView extends StatefulWidget {
  final LokasiController controller;

  const MapView({super.key, required this.controller});

  @override
  State<MapView> createState() => _MapViewState();
}

class _MapViewState extends State<MapView> {
  final MapController _mapController = MapController();
  final LatLng _defaultCenter = const LatLng(-6.969282, 107.628159);

  Future<void> _onMapTapped(TapPosition tapPosition, LatLng point) async {
    if (widget.controller.isLoading) return;

    final LokasiModel lokasiBaru = await widget.controller.prosesTitikPeta(
      point,
    );

    if (!mounted) return;

    // Mengembalikan data lokasi ke HomeView tanpa membuka page baru
    Navigator.pop(context, lokasiBaru);
  }

  Future<void> _pusatkanKeLokasiSaya() async {
    final LatLng? posisi = await widget.controller.ambilPosisiSekarang();
    if (posisi != null) {
      _mapController.move(posisi, 16.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tersimpan = widget.controller.daftarLokasi;
    final jumlahMarker = tersimpan.length;
    final teksBanner = jumlahMarker == 0
        ? 'Ketuk titik pada peta untuk menambahkan lokasi.'
        : 'Menampilkan $jumlahMarker marker. Ketuk peta untuk menambah lokasi baru.';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Lokasi'),
        backgroundColor: const Color(0xFFA7C7F9),
      ),
      body: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          return Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: MapOptions(
                  initialCenter: tersimpan.isNotEmpty
                      ? LatLng(
                          tersimpan.last.latitude,
                          tersimpan.last.longitude,
                        )
                      : _defaultCenter,
                  initialZoom: 15.5,
                  onTap: _onMapTapped,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.telkom.ppb_modul14',
                  ),
                  MarkerLayer(
                    markers: tersimpan.map((lokasi) {
                      return Marker(
                        point: LatLng(lokasi.latitude, lokasi.longitude),
                        width: 40,
                        height: 40,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.red,
                          size: 40,
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.touch_app, color: Colors.blue),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            teksBanner,
                            style: const TextStyle(fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (widget.controller.isLoading)
                Container(
                  color: Colors.black26,
                  child: const Center(child: CircularProgressIndicator()),
                ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _pusatkanKeLokasiSaya,
        backgroundColor: const Color(0xFFD6E4FF),
        child: const Icon(Icons.my_location, color: Colors.black87),
      ),
    );
  }
}
