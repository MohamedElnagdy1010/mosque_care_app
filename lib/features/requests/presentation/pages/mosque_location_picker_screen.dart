import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

class MosqueLocationPickerScreen extends StatefulWidget {
  const MosqueLocationPickerScreen({super.key, this.initialLocation});

  final LatLng? initialLocation;

  @override
  State<MosqueLocationPickerScreen> createState() =>
      _MosqueLocationPickerScreenState();
}

class _MosqueLocationPickerScreenState
    extends State<MosqueLocationPickerScreen> {
  static const _brown = Color(0xFF4A2A16);

  static const _defaultCenter = LatLng(24.4686, 46.2736);

  LatLng? _selectedLocation;

  @override
  void initState() {
    super.initState();
    _selectedLocation = widget.initialLocation;
  }

  @override
  Widget build(BuildContext context) {
    final location = _selectedLocation;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF4E2),
      appBar: AppBar(
        title: const Text('تحديد موقع المسجد'),
        centerTitle: true,
        foregroundColor: _brown,
        backgroundColor: const Color(0xFFFFF4E2),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'اضغط على موقع المسجد الصحيح على الخريطة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _brown),
            ),
          ),
          Expanded(
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: location ?? _defaultCenter,
                    initialZoom: 15,
                    maxZoom: 19,
                    onTap: (_, point) {
                      setState(() {
                        _selectedLocation = point;
                      });
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.mosqueCareApp',
                    ),
                    if (location != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: location,
                            width: 48,
                            height: 48,
                            alignment: Alignment.topCenter,
                            child: const Icon(
                              Icons.location_on,
                              color: _brown,
                              size: 48,
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
                Positioned(
                  bottom: 4,
                  right: 4,
                  child: Material(
                    color: Colors.white,
                    child: InkWell(
                      onTap: () async {
                        await launchUrl(
                          Uri.parse('https://www.openstreetmap.org/copyright'),
                          mode: LaunchMode.externalApplication,
                        );
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Text(
                          '© OpenStreetMap contributors',
                          style: TextStyle(fontSize: 10),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Text(
                    location == null
                        ? 'لم يتم تحديد الموقع بعد'
                        : '${location.latitude.toStringAsFixed(6)}, '
                              '${location.longitude.toStringAsFixed(6)}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: _brown),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: location == null
                          ? null
                          : () {
                              Navigator.of(context).pop(location);
                            },
                      icon: const Icon(Icons.check),
                      label: const Text('تأكيد الموقع'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _brown,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
