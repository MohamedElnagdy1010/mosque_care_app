import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../domain/entities/mosque.dart';

class MosqueMapMarkers extends StatelessWidget {
  const MosqueMapMarkers({
    super.key,
    required this.mosques,
    required this.onMosqueSelected,
  });

  final List<Mosque> mosques;
  final ValueChanged<Mosque> onMosqueSelected;
  static const _ink = KhademColors.ink;
  static const _cellSize = 52;

  @override
  Widget build(BuildContext context) {
    final camera = MapCamera.of(context);
    final zoom = camera.zoom.floorToDouble();
    final cells = <(int, int), List<Mosque>>{};

    for (final mosque in mosques) {
      final offset = camera.projectAtZoom(
        LatLng(mosque.latitude!, mosque.longitude!),
        zoom,
      );
      final key = (
        (offset.dx / _cellSize).floor(),
        (offset.dy / _cellSize).floor(),
      );
      cells.putIfAbsent(key, () => []).add(mosque);
    }

    return MarkerLayer(
      markers: [
        for (final cell in cells.values) _marker(context, camera, cell),
      ],
    );
  }

  Marker _marker(BuildContext context, MapCamera camera, List<Mosque> cell) {
    final center = LatLng(
      cell.fold<double>(0, (sum, mosque) => sum + mosque.latitude!) /
          cell.length,
      cell.fold<double>(0, (sum, mosque) => sum + mosque.longitude!) /
          cell.length,
    );
    final isCluster = cell.length > 1;
    return Marker(
      point: center,
      width: 44,
      height: 44,
      child: Material(
        color: _ink,
        shape: const CircleBorder(
          side: BorderSide(color: Colors.white, width: 2),
        ),
        elevation: 3,
        child: IconButton(
          color: Colors.white,
          tooltip: isCluster ? '${cell.length} مساجد' : cell.single.name,
          icon: isCluster
              ? Text(
                  '${cell.length}',
                  style: const TextStyle(color: Colors.white),
                )
              : const Icon(Icons.mosque_outlined, size: 20),
          onPressed: () async {
            if (!isCluster) {
              onMosqueSelected(cell.single);
              return;
            }
            final maxZoom = camera.maxZoom ?? 19;
            if (camera.zoom < maxZoom) {
              MapController.of(context)
                  .move(center, math.min(maxZoom, camera.zoom + 2));
              return;
            }
            final selected = await showModalBottomSheet<Mosque>(
              context: context,
              showDragHandle: true,
              builder: (context) => SafeArea(
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final mosque in cell)
                      ListTile(
                        leading: const Icon(Icons.mosque_outlined),
                        title: Text(mosque.name),
                        onTap: () => Navigator.pop(context, mosque),
                      ),
                  ],
                ),
              ),
            );
            if (selected != null && context.mounted) onMosqueSelected(selected);
          },
        ),
      ),
    );
  }
}
