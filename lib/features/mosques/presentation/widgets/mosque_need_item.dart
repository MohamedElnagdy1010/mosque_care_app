import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:mosque_care_app/core/widgets/photo_frame.dart';

class MosqueNeedItem extends StatelessWidget {
  const MosqueNeedItem({super.key, required this.data});

  final Map<String, dynamic> data;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;
  static const _muted = KhademColors.muted;

  String _read(String key) {
    return data[key]?.toString().trim() ?? '';
  }

  String? get _photoUrl {
    final photo = data['photo'];

    if (photo is! Map) return null;

    final url = photo['url']?.toString().trim();

    if (url == null || url.isEmpty) return null;

    final uri = Uri.tryParse(url);

    if (uri == null || uri.scheme != 'https' || uri.host.isEmpty) {
      return null;
    }

    return url;
  }

  Color get _priorityColor {
    switch (_read('admin_priority')) {
      case 'high':
        return const Color(0xFFB91C1C);
      case 'medium':
        return const Color(0xFFB45309);
      case 'low':
        return const Color(0xFF15803D);
      default:
        return _muted;
    }
  }

  Color get _statusColor {
    switch (_read('status')) {
      case 'completed':
        return const Color(0xFF15803D);
      case 'in_progress':
        return const Color(0xFF2563EB);
      case 'under_review':
        return const Color(0xFFB45309);
      default:
        return _muted;
    }
  }

  @override
  Widget build(BuildContext context) {
    final name = _read('name');
    final category = _read('category_label');
    final group = _read('group_label');
    final notes = _read('notes');
    final priority = _read('admin_priority_label');
    final status = _read('status_label');
    final photoUrl = _photoUrl;

    final categoryText = [
      category,
      group,
    ].where((value) => value.isNotEmpty).join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: KhademColors.tint,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _gold.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.build_circle_outlined, color: _gold, size: 26),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name.isEmpty ? 'احتياج غير محدد' : name,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: _ink,
                      ),
                    ),
                    if (categoryText.isNotEmpty)
                      Text(
                        categoryText,
                        style: const TextStyle(fontSize: 12, color: _muted),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _NeedBadge(
                text: status.isEmpty ? 'حالة غير محددة' : status,
                color: _statusColor,
              ),
              _NeedBadge(
                text: priority.isEmpty
                    ? 'أولوية غير محددة'
                    : 'الأولوية: $priority',
                color: _priorityColor,
              ),
            ],
          ),
          if (notes.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(notes, style: const TextStyle(color: _ink, fontSize: 13)),
          ],
          if (photoUrl != null) ...[
            const SizedBox(height: 12),
            PhotoFrame(
              radius: 10,
              child: Image.network(
                photoUrl,
                width: double.infinity,
                height: 140,
                fit: BoxFit.cover,
                cacheWidth: 800,
                errorBuilder: (_, _, _) {
                  return const SizedBox(
                    height: 80,
                    child: Center(
                      child: Icon(Icons.broken_image_outlined, color: _muted),
                    ),
                  );
                },
                loadingBuilder: (context, child, progress) {
                  if (progress == null) return child;

                  return const SizedBox(
                    height: 140,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: _gold,
                        strokeWidth: 2,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NeedBadge extends StatelessWidget {
  const _NeedBadge({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
