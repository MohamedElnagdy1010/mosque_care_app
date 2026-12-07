import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';

import '../../../auth/presentation/widgets/auth_guard.dart';
import '../../domain/entities/new_mosque_draft.dart';
import '../widgets/new_mosque_form.dart';

class NewMosqueScreen extends StatelessWidget {
  const NewMosqueScreen({super.key, this.initialDraft});

  final NewMosqueDraft? initialDraft;

  @override
  Widget build(BuildContext context) {
    return AuthGuard(
      builder: (context) => Scaffold(
        backgroundColor: KhademColors.background,
        appBar: AppBar(
          title: Text(
            initialDraft == null ? 'إضافة مسجد جديد' : 'تعديل بيانات المسجد',
          ),
          centerTitle: true,
          backgroundColor: KhademColors.background,
          foregroundColor: KhademColors.ink,
        ),
        body: SafeArea(
          child: NewMosqueForm(
            initialDraft: initialDraft,
            onSave: (draft) {
              Navigator.of(context).pop(draft);
            },
          ),
        ),
      ),
    );
  }
}
