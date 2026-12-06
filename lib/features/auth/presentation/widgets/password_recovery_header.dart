import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

class PasswordRecoveryHeader extends StatelessWidget {
  const PasswordRecoveryHeader({super.key, required this.isSuccess});

  final bool isSuccess;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 350),
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _gold.withValues(alpha: 0.15),
            border: Border.all(color: _gold, width: 1.5),
          ),
          child: Icon(
            isSuccess
                ? Icons.mark_email_read_outlined
                : Icons.lock_reset_rounded,
            size: 48,
            color: _ink,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          isSuccess ? 'تم استلام طلبك' : 'نسيت كلمة المرور؟',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: _ink,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          isSuccess
              ? 'تحقق من بريدك الإلكتروني واتبع التعليمات لاستعادة كلمة المرور.'
              : 'أدخل اسم المستخدم لطلب رابط استعادة كلمة المرور.',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 15,
            height: 1.7,
            color: KhademColors.primary,
          ),
        ),
      ],
    );
  }
}
