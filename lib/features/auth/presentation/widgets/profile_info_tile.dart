import 'package:flutter/material.dart';

import '../../../../core/theme/khadem_theme.dart';

class ProfileInfoTile extends StatelessWidget {
  const ProfileInfoTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    this.isLtr = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isLtr;

  static const _brown = KhademColors.darkBrown;
  static const _gold = KhademColors.gold;
  static const _muted = Color(0xFF9B8B7A);

  @override
  Widget build(BuildContext context) {
    final hasValue = value.trim().isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: KhademColors.cream,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: _gold),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: _muted, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  hasValue ? value : 'غير متوفر',
                  textDirection: isLtr && hasValue
                      ? TextDirection.ltr
                      : TextDirection.rtl,
                  style: const TextStyle(
                    color: _brown,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
