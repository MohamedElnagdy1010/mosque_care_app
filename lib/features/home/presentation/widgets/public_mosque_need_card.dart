import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

import '../../domain/entities/public_need.dart';

class PublicMosqueNeedCard extends StatelessWidget {
  const PublicMosqueNeedCard({
    super.key,
    required this.mosqueName,
    required this.needs,
  });

  final String mosqueName;
  final List<PublicNeed> needs;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _gold.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.mosque_outlined, color: _gold, size: 26),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  mosqueName,
                  style: const TextStyle(
                    color: _ink,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 24),
          ...needs.map(
            (need) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NeedRow(need: need),
            ),
          ),
        ],
      ),
    );
  }
}

class _NeedRow extends StatelessWidget {
  const _NeedRow({required this.need});

  final PublicNeed need;

  Color get _priorityColor {
    switch (need.priority) {
      case 'high':
        return const Color(0xFFB91C1C);
      case 'medium':
        return const Color(0xFFB45309);
      case 'low':
        return const Color(0xFF15803D);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(
          Icons.build_circle_outlined,
          size: 22,
          color: KhademColors.primary,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                need.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                need.statusLabel.isNotEmpty
                    ? need.statusLabel
                    : 'الحالة غير محددة',
                style: const TextStyle(color: Colors.grey, fontSize: 12),
              ),
              if (need.notes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(need.notes, style: const TextStyle(fontSize: 12)),
              ],
            ],
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
          decoration: BoxDecoration(
            color: _priorityColor.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            need.priorityLabel.isNotEmpty ? need.priorityLabel : 'غير محددة',
            style: TextStyle(
              color: _priorityColor,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }
}
