import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

class RequestSupervisorFields extends StatelessWidget {
  const RequestSupervisorFields({
    super.key,
    required this.nameController,
    required this.phoneController,
    this.roleController,
    this.title = 'بيانات مقدم الطلب',
  });

  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController? roleController;
  final String title;

  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: KhademColors.outline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: _ink,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: nameController,
            textInputAction: TextInputAction.next,
            decoration: _decoration('الاسم', Icons.person_outline),
          ),

          const SizedBox(height: 12),

          TextFormField(
            controller: phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: roleController == null
                ? TextInputAction.done
                : TextInputAction.next,
            maxLength: 10,
            decoration: _decoration(
              'رقم الجوال',
              Icons.phone_outlined,
            ).copyWith(counterText: '', hintText: '05XXXXXXXX'),
          ),

          if (roleController != null) ...[
            const SizedBox(height: 12),
            TextFormField(
              controller: roleController,
              textInputAction: TextInputAction.done,
              decoration: _decoration('الصفة', Icons.badge_outlined),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: _ink),
      prefixIcon: Icon(icon, color: _gold),
      filled: true,
      fillColor: KhademColors.tint,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: KhademColors.evergreen, width: 1.5),
      ),
    );
  }
}
