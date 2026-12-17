import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/widgets/riwaq_osm_layer.dart';

class MosqueLocationPickerScreen extends StatefulWidget {
  const MosqueLocationPickerScreen({super.key, this.initialLocation});

  final LatLng? initialLocation;

  @override
  State<MosqueLocationPickerScreen> createState() =>
      _MosqueLocationPickerScreenState();
}

class _MosqueLocationPickerScreenState
    extends State<MosqueLocationPickerScreen> {
  static const _ink = KhademColors.ink;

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
      backgroundColor: KhademColors.background,
      appBar: AppBar(
        title: const Text('تحديد موقع المسجد'),
        centerTitle: true,
        foregroundColor: _ink,
        backgroundColor: KhademColors.background,
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'اضغط على موقع المسجد الصحيح على الخريطة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: _ink),
            ),
          ),
          Expanded(
            child: FlutterMap(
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
                const RiwaqOsmTileLayer(),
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
                          color: _ink,
                          size: 48,
                        ),
                      ),
                    ],
                  ),
                const RiwaqOsmAttribution(),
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
                    style: const TextStyle(color: _ink),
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
                        backgroundColor: _ink,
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
