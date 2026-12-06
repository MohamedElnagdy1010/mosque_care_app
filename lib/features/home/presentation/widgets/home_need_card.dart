import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:mosque_care_app/core/widgets/photo_frame.dart';
import 'package:animations/animations.dart';

class HomeNeedCard extends StatelessWidget {
  const HomeNeedCard({
    super.key,
    required this.title,
    required this.image,
    this.progress,
    this.onTap,
    this.priorityCount,

    this.openBuilder,
  });

  final String title;
  final String image;
  final double? progress;
  final VoidCallback? onTap;

  final WidgetBuilder? openBuilder;

  final int? priorityCount;

  static const ink = KhademColors.ink;
  static const gold = KhademColors.accent;

  Widget _buildOpenContainer(BuildContext context) {
    return OpenContainer(
      transitionType: ContainerTransitionType.fadeThrough,
      transitionDuration: MediaQuery.disableAnimationsOf(context)
          ? Duration.zero
          : const Duration(milliseconds: 320),
      closedElevation: 0,
      openElevation: 0,
      closedColor: Colors.white,
      openColor: KhademColors.background,
      closedShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      openBuilder: (context, _) => openBuilder!(context),

      closedBuilder: (context, openContainer) {
        return Material(
          color: Colors.white,
          child: InkWell(onTap: openContainer, child: _buildCardContent()),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (openBuilder != null) {
      return PhotoFrame(child: _buildOpenContainer(context));
    }

    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: KhademColors.shadow,
      borderRadius: BorderRadius.circular(14),
      clipBehavior: Clip.antiAlias,
      child: InkWell(onTap: onTap, child: _buildCardContent()),
    );
  }

  IconData _getFallbackIcon() {
    if (title.contains('سباكة')) return Icons.plumbing;
    if (title.contains('صوتيات')) return Icons.volume_up_outlined;
    if (title.contains('أبواب')) return Icons.door_front_door_outlined;
    if (title.contains('ترميم')) return Icons.handyman_outlined;
    if (title.contains('نظافة')) return Icons.cleaning_services_outlined;
    if (title.contains('مرافق')) return Icons.location_city_outlined;

    return Icons.mosque_outlined;
  }

  Widget _buildFallbackIcon() {
    return Container(
      color: KhademColors.mint,
      alignment: Alignment.center,
      child: Icon(_getFallbackIcon(), size: 42, color: ink),
    );
  }

  Widget _buildCardContent() {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: KhademColors.outline),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Expanded(
            child: SizedBox(
              width: double.infinity,
              child: image.isNotEmpty
                  ? Image.asset(
                      image,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return _buildFallbackIcon();
                      },
                    )
                  : _buildFallbackIcon(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: ink,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
                if (priorityCount != null && priorityCount! > 0)
                  Text(
                    '$priorityCount احتياج ذو أولوية',
                    style: const TextStyle(
                      fontSize: 9,
                      color: Color(0xFFB45309),
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                const SizedBox(height: 5),

                if (progress != null) ...[
                  LinearProgressIndicator(
                    value: progress!.clamp(0.0, 1.0),
                    minHeight: 5,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: KhademColors.outline,
                    color: gold,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${(progress! * 100).round()}%',
                    style: const TextStyle(fontSize: 9, color: ink),
                  ),
                ] else
                  const Text(
                    'لا تتوفر نسبة إنجاز',
                    style: TextStyle(fontSize: 9, color: ink),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
