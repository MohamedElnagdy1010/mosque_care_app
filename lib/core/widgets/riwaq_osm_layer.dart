import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';

class RiwaqOsmTileLayer extends StatelessWidget {
  const RiwaqOsmTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'sa.org.masajidmuzahimiyah.khadem',
    );
  }
}

class RiwaqOsmAttribution extends StatelessWidget {
  const RiwaqOsmAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomRight,
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: () async {
            final opened = await launchUrl(
              Uri.https('www.openstreetmap.org', '/copyright'),
              mode: LaunchMode.externalApplication,
            );
            if (!opened && context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('تعذر فتح معلومات الخريطة.')),
              );
            }
          },
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              '© OpenStreetMap contributors',
              textDirection: TextDirection.ltr,
              style: TextStyle(fontSize: 11),
            ),
          ),
        ),
      ),
    );
  }
}
