import 'package:flutter/material.dart';

import '../controllers/lokasi_controller.dart';
import '../models/lokasi_model.dart';
import 'map_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  final LokasiController _controller = LokasiController();

  Future<void> _bukaPeta() async {
    // Membuka MapView dan menunggu data LokasiModel dikembalikan via Navigator.pop
    final LokasiModel? hasilLokasi = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => MapView(controller: _controller)),
    );

    // Jika ada titik lokasi yang dipilih, tambahkan ke controller
    if (hasilLokasi != null) {
      _controller.tambahLokasi(hasilLokasi);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Lokasi'),
        backgroundColor: const Color(0xFFA7C7F9),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final listLokasi = _controller.daftarLokasi;

          if (listLokasi.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(
                      Icons.location_off_outlined,
                      size: 64,
                      color: Colors.grey,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'Belum ada lokasi yang ditambahkan.\nTekan tombol + untuk memilih lokasi di peta.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 15),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: listLokasi.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final item = listLokasi[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 8,
                  horizontal: 8,
                ),
                leading: CircleAvatar(
                  backgroundColor: Colors.red.shade50,
                  child: const Icon(Icons.location_on, color: Colors.red),
                ),
                title: Text(
                  item.address,
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    'Latitude: ${item.latitude.toStringAsFixed(6)}\nLongitude: ${item.longitude.toStringAsFixed(6)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _bukaPeta,
        backgroundColor: const Color(0xFFD6E4FF),
        child: const Icon(Icons.add_location_alt, color: Colors.black87),
      ),
    );
  }
}
