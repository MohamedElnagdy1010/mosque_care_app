import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/utils/mosque_location_validator.dart';

import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/network/api_client.dart';
import '../../../home/presentation/models/user_role.dart';
import '../../data/repositories/remote_mosque_repository.dart';
import '../../domain/entities/mosque.dart';

class MosqueMapScreen extends StatefulWidget {
  const MosqueMapScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<MosqueMapScreen> createState() => _MosqueMapScreenState();
}

class _MosqueMapScreenState extends State<MosqueMapScreen> {
  late final Future<List<Mosque>> _mosquesFuture;

  @override
  void initState() {
    super.initState();
    _mosquesFuture = _loadMosques();
  }

  Future<List<Mosque>> _loadMosques() async {
    final repository = RemoteMosqueRepository(context.read<ApiClient>());

    final mosques = <Mosque>[];
    final existingIds = <String>{};

    int page = 1;

    while (true) {
      final result = await repository.getDirectoryPage(page: page, perPage: 20);

      if (!mounted) return [];

      if (result.page != page) {
        throw const FormatException('رقم صفحة المساجد غير صالح.');
      }

      mosques.addAll(
        result.items.where((mosque) => existingIds.add(mosque.id)),
      );

      if (page >= result.totalPages || result.items.isEmpty) {
        break;
      }

      page++;
    }

    return mosques.where(MosqueLocationValidator.hasValidCoordinates).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('خريطة المساجد')),

      body: FutureBuilder(
        future: _mosquesFuture,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('تعذر تحميل مواقع المساجد'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final mosques = snapshot.data!;

          return Stack(
            children: [
              FlutterMap(
                options: const MapOptions(
                  initialCenter: LatLng(24.4686, 46.2736),
                  initialZoom: 12,
                ),
                children: [
                  TileLayer(
                    urlTemplate:
                        'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.mosque_care_app',
                  ),
                  MarkerLayer(
                    markers: mosques.map((mosque) {
                      return Marker(
                        point: LatLng(mosque.latitude!, mosque.longitude!),
                        width: 44,
                        height: 44,
                        child: const Icon(
                          Icons.location_on,
                          color: Color(0xFF8A5A2B),
                          size: 40,
                        ),
                      );
                    }).toList(),
                  ),
                  const RichAttributionWidget(
                    attributions: [
                      TextSourceAttribution('OpenStreetMap contributors'),
                    ],
                  ),
                ],
              ),
              if (mosques.isEmpty)
                Positioned(
                  top: 16,
                  left: 16,
                  right: 16,
                  child: Card(
                    child: Padding(
                      padding: EdgeInsets.all(12),
                      child: Text(
                        'لا توجد مواقع مساجد متاحة على الخريطة حاليًا',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
