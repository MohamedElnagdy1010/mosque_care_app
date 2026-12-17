import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

class MosqueNeedsLockedCard extends StatelessWidget {
  const MosqueNeedsLockedCard({super.key, required this.onLogin});

  final VoidCallback onLogin;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;
  static const _muted = KhademColors.muted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: KhademColors.outline),
      ),
      child: Column(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: _gold.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline_rounded,
              size: 30,
              color: _gold,
            ),
          ),

          const SizedBox(height: 14),

          const Text(
            'تفاصيل احتياجات المسجد',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: _ink,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'سجّل دخولك للاطلاع على تفاصيل الاحتياجات '
            'والصور وحالة كل احتياج.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, height: 1.6, color: _muted),
          ),

          const SizedBox(height: 18),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login_rounded, size: 20),
              label: const Text(
                'تسجيل الدخول',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: KhademColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
