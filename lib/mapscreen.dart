import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

// Halaman lain di folder yang sama.
// Jika Anda sudah membuatnya, aktifkan import ini.
// import 'qr_scanner_page.dart';
// import 'profile_drawer.dart'; // Akan digunakan untuk menu

class MapScreen extends StatefulWidget {
  final String username;
  const MapScreen({super.key, required this.username});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final MapController _mapController = MapController();
  // scaffold key should be stored so we can open drawer or show snackbars
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Track current map center & zoom because MapController getters vary between
  // flutter_map versions. We update these in onPositionChanged.
  LatLng _currentCenter = LatLng(-7.6310, 111.5300);
  double _currentZoom = 14.0;

  // Data Stasiun Payung di Lokasi Utama Madiun
  final List<Map<String, dynamic>> _stationData = [
    // 1. Alun-Alun Kota Madiun (Pusat Peta)
    {'id': 'alun2', 'lat': -7.6310, 'lng': 111.5300, 'count': 20},

    // 2. Mall Matahari Plaza Madiun
    {'id': 'matahari', 'lat': -7.6334, 'lng': 111.5235, 'count': 10},

    // 3. Stadion Wilis Madiun
    {'id': 'stadion', 'lat': -7.6180, 'lng': 111.5305, 'count': 5},

    // 4. Pasar Besar Madiun
    {'id': 'pasar', 'lat': -7.6315, 'lng': 111.5270, 'count': 12},

    // 5. Stasiun Kosong (Grey Marker)
    {'id': 'kosong', 'lat': -7.6250, 'lng': 111.5350, 'count': 0},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Kunci untuk membuka Drawer (jika diimplementasikan)
      key: _scaffoldKey,

      // drawer: ProfileDrawer(username: widget.username), // Contoh implementasi Drawer
      body: Stack(
        children: <Widget>[
          // --- LAPISAN 1: PETA DENGAN flutter_map ---
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentCenter, // Pusat di Alun-Alun Madiun
              initialZoom: _currentZoom,
              // Keep track of map position so zoom buttons can work reliably
              onPositionChanged: (position, hasGesture) {
                setState(() {
                  try {
                    final posCenter = position.center;
                    if (posCenter != null) {
                      _currentCenter = posCenter;
                    }
                    final posZoom = position.zoom;
                    if (posZoom != null) {
                      _currentZoom = (posZoom as num).toDouble();
                    }
                  } catch (_) {
                    // Some flutter_map versions use different event objects; ignore errors here
                  }
                });
              },
              interactionOptions: InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              // Tile Layer (Sumber Peta OSM)
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.example.umbrella_rental_app',
              ),

              // Marker Layer (Stasiun Payung)
              MarkerLayer(
                markers: _stationData.map((station) {
                  return Marker(
                    width: 60.0,
                    height: 60.0,
                    point: LatLng(station['lat'], station['lng']),
                    child: _buildCustomUmbrellaMarker(station['count'] as int),
                  );
                }).toList(),
              ),
            ],
          ),

          // --- LAPISAN 2: HEADER/TOP BAR ---
          Positioned(
            top: 50.0,
            left: 15.0,
            right: 15.0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                // Tombol Menu (Hamburger Icon)
                _buildCircularButton(
                  icon: Icons.menu,
                  onPressed: () {
                    // Jika menggunakan Drawer: Scaffold.of(context).openDrawer();
                    print("Buka Menu untuk user: ${widget.username}");
                  },
                ),
                // Banner Promo
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.yellow[700],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    '-50% pada 1 sewa',
                    style: TextStyle(
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // --- LAPISAN 3: KONTROL PETA (Zoom In/Out) ---
          Positioned(
            right: 15.0,
            top: MediaQuery.of(context).size.height / 2 - 80,
            child: Column(
              children: <Widget>[
                _buildZoomButton(Icons.add, () {
                  final newZoom = (_currentZoom + 1)
                      .clamp(1.0, 19.0)
                      .toDouble();
                  _mapController.move(_currentCenter, newZoom);
                }),
                const SizedBox(height: 1),
                _buildZoomButton(Icons.remove, () {
                  final newZoom = (_currentZoom - 1)
                      .clamp(1.0, 19.0)
                      .toDouble();
                  _mapController.move(_currentCenter, newZoom);
                }),
              ],
            ),
          ),

          // --- LAPISAN 4: BOTTOM PANEL & FABs ---
          Positioned(
            bottom: 30.0,
            left: 20.0,
            right: 20.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                // Tombol Lokasi Saya
                _buildCircularButton(
                  icon: Icons.send,
                  onPressed: () {
                    print(
                      "TODO: Pindah ke Lokasi Saya (memerlukan geolocator)",
                    );
                  },
                  backgroundColor: Colors.white,
                  iconColor: Colors.grey[700],
                ),
                const SizedBox(height: 15),

                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: const [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 10,
                        offset: Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: <Widget>[
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bagaimana cara sewa payung?',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Text(
                            'Instruksi singkat',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),

                      // Tombol QR Scanner
                      _buildCircularButton(
                        icon: Icons.qr_code_scanner,
                        onPressed: () {
                          // TODO: Ganti dengan Navigator.push(context, MaterialPageRoute(builder: (context) => const QRScannerPage()));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                "Fitur QR Scanner belum diimplementasikan!",
                              ),
                            ),
                          );
                        },
                        backgroundColor: Colors.blue[800],
                        iconColor: Colors.white,
                        size: 55,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  // ☂ CUSTOM MARKER DENGAN WIDGET (MENGGUNAKAN ICON PAYUNG)
  // ====================================================================

  Widget _buildCustomUmbrellaMarker(int availableCount) {
    final Color markerColor = availableCount > 0
        ? Colors.blue.shade800
        : Colors.grey.shade700;

    return Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: markerColor,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // ICON PAYUNG
          Icon(
            availableCount > 0 ? Icons.umbrella : Icons.umbrella_outlined,
            color: Colors.white,
            size: 30,
          ),

          // Angka Jumlah Payung
          Positioned(
            top: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: Colors.blue.shade900,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.white, width: 1),
              ),
              child: Text(
                availableCount.toString(),
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: 10,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ====================================================================
  // 🔨 WIDGET PEMBANTU
  // ====================================================================

  Widget _buildCircularButton({
    required IconData icon,
    required VoidCallback onPressed,
    Color? backgroundColor = Colors.white,
    Color? iconColor = Colors.black,
    double size = 45.0,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: backgroundColor,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(
              25,
            ), // Perbaikan: Mengganti withOpacity
            blurRadius: 5,
          ),
        ],
      ),
      child: IconButton(
        icon: Icon(icon, color: iconColor, size: size * 0.5),
        onPressed: onPressed,
      ),
    );
  }

  Widget _buildZoomButton(IconData icon, VoidCallback onPressed) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 3)],
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, color: Colors.grey[700], size: 20),
        onPressed: onPressed,
      ),
    );
  }
}
