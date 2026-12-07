import 'package:flutter/material.dart';

import '../../../../core/theme/khadem_colors.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.username,
    required this.password,
    required this.isLoading,
    required this.onSignIn,
    required this.onForgotPassword,
    required this.onContinueAsGuest,
  });

  final TextEditingController username;
  final TextEditingController password;
  final bool isLoading;
  final VoidCallback onSignIn;
  final VoidCallback onForgotPassword;
  final VoidCallback onContinueAsGuest;

  InputDecoration _fieldDecoration(String label, IconData icon) =>
      InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
      );

  @override
  Widget build(BuildContext context) {
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: KhademColors.tint.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: KhademColors.accent, width: 1.5),
        boxShadow: const [
          BoxShadow(
            color: KhademColors.shadow,
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: AutofillGroup(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'مرحبًا بك في خادم',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
                color: KhademColors.ink,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'سجّل دخولك للاستفادة من خدمات خادم',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: KhademColors.primary),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: username,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.username],
              textInputAction: TextInputAction.next,
              decoration: _fieldDecoration(
                'اسم المستخدم',
                Icons.person_outline,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: password,
              obscureText: true,
              textDirection: TextDirection.ltr,
              autofillHints: const [AutofillHints.password],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: isLoading ? null : (_) => onSignIn(),
              decoration: _fieldDecoration('كلمة المرور', Icons.lock_outline),
            ),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(
                onPressed: isLoading ? null : onForgotPassword,
                child: const Text('نسيت كلمة المرور؟'),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: isLoading ? null : onSignIn,
              style: FilledButton.styleFrom(
                minimumSize: const Size(0, 52),
                backgroundColor: KhademColors.primary,
                disabledBackgroundColor: KhademColors.primary,
                foregroundColor: Colors.white,
                shape: buttonShape,
              ),
              child: isLoading
                  ? const SizedBox.square(
                      dimension: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                  : const Text('تسجيل الدخول'),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: isLoading ? null : onContinueAsGuest,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(0, 52),
                foregroundColor: KhademColors.primary,
                backgroundColor: Colors.white,
                side: const BorderSide(color: KhademColors.accent, width: 1.5),
                shape: buttonShape,
              ),
              child: const Text('الدخول كزائر'),
            ),
          ],
        ),
      ),
    );
  }
}
