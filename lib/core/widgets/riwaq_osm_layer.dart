import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/khadem_config.dart';
import '../diagnostics/app_diagnostics.dart';

class RiwaqOsmTileLayer extends StatelessWidget {
  const RiwaqOsmTileLayer({super.key});

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: KhademConfig.mapTileUrl,
      userAgentPackageName: 'sa.org.masajidmuzahimiyah.khadem',
    );
  }
}

class RiwaqOsmAttribution extends StatelessWidget {
  const RiwaqOsmAttribution({super.key});

  @override
  Widget build(BuildContext context) {
    final attribution = KhademConfig.mapAttribution;
    final attributionUrl =
        KhademConfig.mapAttributionUrl ??
        Uri.https('www.openstreetmap.org', '/copyright');
    return Align(
      alignment: Alignment.bottomRight,
      child: Material(
        color: Colors.white,
        child: InkWell(
          onTap: () async {
            try {
              if (await launchUrl(
                attributionUrl,
                mode: LaunchMode.externalApplication,
              )) {
                return;
              }
            } catch (error) {
              logHandledError('Open map attribution', error);
            }

            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('تعذر فتح معلومات الخريطة.')),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
            child: Text(
              attribution.isEmpty
                  ? '© OpenStreetMap contributors'
                  : attribution,
              textDirection: TextDirection.ltr,
              style: const TextStyle(fontSize: 11),
            ),
          ),
        ),
      ),
    );
  }
}
