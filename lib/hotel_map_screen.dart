import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:free_map/free_map.dart';
import 'package:geolocator/geolocator.dart';

class HotelMapScreen extends StatefulWidget {
  const HotelMapScreen({super.key});

  @override
  State<HotelMapScreen> createState() => _HotelMapScreenState();
}

class _HotelMapScreenState extends State<HotelMapScreen> {
  final MapController _mapController = MapController();
  static const LatLng _fcsit = LatLng(1.46829, 110.42905);

  Position? _userPosition;
  String? _permissionMessage;
  String? _nearestHotelMessage;

  Future<void> _locateMe(List<QueryDocumentSnapshot> hotels) async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        _permissionMessage =
            'Location services are disabled. Please turn on GPS.';
      });
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      setState(() {
        _permissionMessage = 'Location permission is off. Enable location access to find nearby hotels.';
      });
      return;
    }

    final pos = await Geolocator.getCurrentPosition();
    _mapController.move(LatLng(pos.latitude, pos.longitude), 15.5);

    String? nearestName;
    double minMeters = double.infinity;

    for (final doc in hotels) {
      final data = (doc.data() as Map<String, dynamic>?) ?? {};
      final lat = (data['latitude'] as num?)?.toDouble();
      final lng = (data['longitude'] as num?)?.toDouble();
      if (lat != null && lng != null) {
        final dist = Geolocator.distanceBetween(
          pos.latitude,
          pos.longitude,
          lat,
          lng,
        );
        if (dist < minMeters) {
          minMeters = dist;
          nearestName = data['name'] as String? ?? 'Hotel';
        }
      }
    }

    setState(() {
      _permissionMessage = null;
      _userPosition = pos;
      if (nearestName != null) {
        _nearestHotelMessage =
            'Nearest hotel: $nearestName (${(minMeters / 1000).toStringAsFixed(2)} km away)';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final mapTilerKey = dotenv.env['MAPTILER_KEY'] ?? '';

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('hotels').snapshots(),
      builder: (context, snapshot) {
        final List<QueryDocumentSnapshot> hotelDocs = snapshot.data?.docs ?? [];
        final markers = <Marker>[
          const Marker(
            point: _fcsit,
            child: Tooltip(
              message: 'FCSIT, UNIMAS',
              child: Icon(Icons.school, color: Colors.indigo, size: 34),
            ),
          ),
          ...hotelDocs.map((doc) {
            final d = (doc.data() as Map<String, dynamic>?) ?? {};
            final lat = (d['latitude'] as num?)?.toDouble() ?? 1.46829;
            final lng = (d['longitude'] as num?)?.toDouble() ?? 110.42905;
            return Marker(
              point: LatLng(lat, lng),
              child: Tooltip(
                message: (d['name'] as String?) ?? 'Hotel',
                child: const Icon(Icons.hotel, color: Colors.amber, size: 34),
              ),
            );
          }),
          if (_userPosition != null)
            Marker(
              point: LatLng(_userPosition!.latitude, _userPosition!.longitude),
              child: const Icon(
                Icons.my_location,
                color: Colors.blue,
                size: 30,
              ),
            ),
        ];

        return Scaffold(
          appBar: AppBar(title: const Text('Nearby Hotels Map')),
          body: Stack(
            children: [
              FlutterMap(
                mapController: _mapController,
                options: const MapOptions(
                  initialCenter: _fcsit,
                  initialZoom: 15.0,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://api.maptiler.com/maps/openstreetmap/{z}/{x}/{y}.jpg?key=$mapTilerKey',
                    userAgentPackageName: 'my.unimas.hotel_reservation_app',
                  ),
                  MarkerLayer(rotate: true, markers: markers),
                ],
              ),
              if (_permissionMessage != null)
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Material(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(
                        _permissionMessage!,
                        style: TextStyle(
                          color: Colors.red.shade900,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              if (_nearestHotelMessage != null)
                Positioned(
                  bottom: 16,
                  left: 16,
                  right: 88,
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Text(_nearestHotelMessage!),
                    ),
                  ),
                ),
            ],
          ),
          floatingActionButton: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FloatingActionButton.small(
                heroTag: 'zoomIn',
                tooltip: 'Zoom In',
                onPressed: () => _mapController.move(
                  _mapController.camera.center,
                  _mapController.camera.zoom + 1,
                ),
                child: const Icon(Icons.add),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'zoomOut',
                tooltip: 'Zoom Out',
                onPressed: () => _mapController.move(
                  _mapController.camera.center,
                  _mapController.camera.zoom - 1,
                ),
                child: const Icon(Icons.remove),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.small(
                heroTag: 'centerFcsit',
                tooltip: 'Center on FCSIT',
                onPressed: () => _mapController.move(_fcsit, 15.0),
                child: const Icon(Icons.school),
              ),
              const SizedBox(height: 8),
              FloatingActionButton.extended(
                heroTag: 'locateMe',
                tooltip: 'Locate Me',
                onPressed: () => _locateMe(hotelDocs),
                icon: const Icon(Icons.my_location),
                label: const Text('Locate Me'),
              ),
            ],
          ),
        );
      },
    );
  }
}
