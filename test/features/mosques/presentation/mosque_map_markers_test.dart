import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:mosque_care_app/features/mosques/domain/entities/mosque.dart';
import 'package:mosque_care_app/features/mosques/presentation/widgets/mosque_map_markers.dart';

void main() {
  testWidgets('allows choosing a mosque when two pins share coordinates', (
    tester,
  ) async {
    const location = LatLng(24.4686, 46.2736);
    const mosques = [
      Mosque(
        id: '1',
        name: 'مسجد 1',
        neighborhood: 'طويق',
        latitude: 24.4686,
        longitude: 46.2736,
      ),
      Mosque(
        id: '2',
        name: 'مسجد 2',
        neighborhood: 'طويق',
        latitude: 24.4686,
        longitude: 46.2736,
      ),
    ];
    Mosque? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: FlutterMap(
            options: const MapOptions(
              initialCenter: location,
              initialZoom: 19,
              maxZoom: 19,
            ),
            children: [
              MosqueMapMarkers(
                mosques: mosques,
                onMosqueSelected: (mosque) => selected = mosque,
              ),
            ],
          ),
        ),
      ),
    );
    await tester.tap(find.byTooltip('2 مساجد'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('مسجد 2'));
    await tester.pumpAndSettle();
    expect(selected?.id, '2');
    expect(tester.takeException(), isNull);
  });
}
