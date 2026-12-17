import 'package:flutter/material.dart';
import 'package:mosque_care_app/core/theme/khadem_colors.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/password_recovery_cubit.dart';
import '../cubit/password_recovery_state.dart';
import '../widgets/password_recovery_header.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.initialUsername = ''});

  final String initialUsername;

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  static const _ink = KhademColors.ink;
  static const _gold = KhademColors.accent;
  static const _background = KhademColors.background;

  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _usernameController;

  @override
  void initState() {
    super.initState();

    _usernameController = TextEditingController(text: widget.initialUsername);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    context.read<PasswordRecoveryCubit>().forgotPassword(
      _usernameController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _ink,
        elevation: 0,
        centerTitle: true,
        title: const Text('استعادة كلمة المرور'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: BlocBuilder<PasswordRecoveryCubit, PasswordRecoveryState>(
                builder: (context, state) {
                  final isLoading =
                      state.status == PasswordRecoveryStatus.loading;

                  final isSuccess =
                      state.status == PasswordRecoveryStatus.success;

                  final isFailure =
                      state.status == PasswordRecoveryStatus.failure;

                  return Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: _gold.withValues(alpha: 0.45)),
                      boxShadow: const [
                        BoxShadow(
                          color: KhademColors.shadow,
                          blurRadius: 20,
                          offset: Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        PasswordRecoveryHeader(isSuccess: isSuccess),

                        const SizedBox(height: 28),

                        if (!isSuccess) ...[
                          Form(
                            key: _formKey,
                            child: TextFormField(
                              controller: _usernameController,
                              enabled: !isLoading,
                              textDirection: TextDirection.ltr,
                              textInputAction: TextInputAction.done,
                              autocorrect: false,
                              enableSuggestions: false,
                              onFieldSubmitted: (_) {
                                if (!isLoading) {
                                  _submit();
                                }
                              },
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'يرجى إدخال اسم المستخدم';
                                }

                                return null;
                              },
                              decoration: InputDecoration(
                                labelText: 'اسم المستخدم',
                                prefixIcon: const Icon(
                                  Icons.person_outline,
                                  color: _ink,
                                ),
                                filled: true,
                                fillColor: _background,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),

                          if (isFailure) ...[
                            const SizedBox(height: 12),
                            Text(
                              state.message ?? 'تعذر إرسال الطلب.',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.red,
                                height: 1.5,
                              ),
                            ),
                          ],

                          const SizedBox(height: 20),

                          FilledButton(
                            onPressed: isLoading ? null : _submit,
                            style: FilledButton.styleFrom(
                              backgroundColor: _ink,
                              foregroundColor: Colors.white,
                              minimumSize: const Size.fromHeight(54),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                            child: isLoading
                                ? const SizedBox(
                                    width: 23,
                                    height: 23,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: _ink,
                                    ),
                                  )
                                : const Text(
                                    'إرسال رابط الاستعادة',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                          ),
                        ],

                        if (isSuccess)
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: _background,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              state.message ?? '',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: _ink,
                                fontSize: 15,
                                height: 1.7,
                              ),
                            ),
                          ),

                        const SizedBox(height: 16),

                        TextButton(
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: const Text(
                            'العودة إلى تسجيل الدخول',
                            style: TextStyle(
                              color: _ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
