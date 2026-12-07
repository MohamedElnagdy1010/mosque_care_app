import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../../core/theme/khadem_theme.dart';

import '../../../../core/diagnostics/app_diagnostics.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/riwaq_osm_layer.dart';
import '../../../home/presentation/models/user_role.dart';
import '../../data/repositories/remote_mosque_repository.dart';
import '../../domain/entities/mosque.dart';
import '../../domain/utils/mosque_location_validator.dart';
import '../widgets/mosque_map_details.dart';
import '../widgets/mosque_map_markers.dart';

class MosqueMapScreen extends StatefulWidget {
  const MosqueMapScreen({super.key, required this.role});

  final UserRole role;

  @override
  State<MosqueMapScreen> createState() => _MosqueMapScreenState();
}

class _MosqueMapScreenState extends State<MosqueMapScreen> {
  static const _mazahimiyah = LatLng(24.4686, 46.2736);
  static const _initialZoom = 12.0;
  static const _brown = KhademColors.darkBrown;

  final _controller = MapController();
  final _mosques = <String, Mosque>{};
  int _nextPage = 1;
  bool _loading = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _loadMosques();
  }

  Future<void> _loadMosques({bool refresh = false}) async {
    if (_loading) return;
    setState(() {
      _loading = true;
      _failed = false;
      if (refresh) _nextPage = 1;
    });

    final repository = RemoteMosqueRepository(context.read<ApiClient>());
    try {
      while (mounted) {
        final result = await repository.getDirectoryPage(
          page: _nextPage,
          perPage: 50,
        );
        if (!mounted) return;
        if (result.page != _nextPage) {
          throw const FormatException('رقم صفحة المساجد غير صالح.');
        }

        setState(() {
          if (_nextPage == 1) _mosques.clear();
          for (final mosque in result.items) {
            if (MosqueLocationValidator.hasValidCoordinates(mosque)) {
              _mosques.putIfAbsent(mosque.id, () => mosque);
            }
          }
        });
        if (_nextPage >= result.totalPages || result.items.isEmpty) break;
        _nextPage++;
      }
    } catch (error) {
      logHandledError('Load mosque map', error);
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _showMosque(Mosque mosque) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => MosqueMapDetails(mosque: mosque, role: widget.role),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('خريطة المساجد'),
        actions: [
          IconButton(
            onPressed: _loading ? null : () => _loadMosques(refresh: true),
            tooltip: 'تحديث مواقع المساجد',
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _controller,
            options: const MapOptions(
              initialCenter: _mazahimiyah,
              initialZoom: _initialZoom,
              maxZoom: 19,
              interactionOptions: InteractionOptions(
                flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
              ),
            ),
            children: [
              const RiwaqOsmTileLayer(),
              MosqueMapMarkers(
                mosques: _mosques.values.toList(growable: false),
                onMosqueSelected: _showMosque,
              ),
              const RiwaqOsmAttribution(),
            ],
          ),
          PositionedDirectional(
            start: 12,
            end: 12,
            top: 12,
            child: Align(
              alignment: AlignmentDirectional.topStart,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8,
                    children: [
                      if (_loading)
                        const SizedBox.square(
                          dimension: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      Text(switch ((_loading, _failed, _mosques.isEmpty)) {
                        (_, true, true) => 'تعذر تحميل مواقع المساجد',
                        (_, true, false) => 'تعذر تحميل باقي المواقع',
                        (true, _, true) => 'جاري تحميل مواقع المساجد…',
                        (_, _, true) => 'لا توجد مواقع مساجد متاحة',
                        _ => 'المساجد على الخريطة (${_mosques.length})',
                      }),
                      if (_failed)
                        TextButton(
                          onPressed: _loadMosques,
                          child: const Text('إعادة المحاولة'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          PositionedDirectional(
            bottom: MediaQuery.paddingOf(context).bottom + 40,
            end: 12,
            child: FloatingActionButton.small(
              heroTag: null,
              tooltip: 'العودة إلى المزاحمية',
              backgroundColor: Colors.white,
              foregroundColor: _brown,
              onPressed: () => _controller.move(_mazahimiyah, _initialZoom),
              child: const Icon(Icons.center_focus_strong),
            ),
          ),
        ],
      ),
    );
  }
}
