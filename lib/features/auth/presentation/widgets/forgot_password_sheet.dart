import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../providers/auth_provider.dart';

Future<void> showForgotPasswordSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const _ForgotPasswordSheet(),
  );
}

class _ForgotPasswordSheet extends ConsumerStatefulWidget {
  const _ForgotPasswordSheet();

  @override
  ConsumerState<_ForgotPasswordSheet> createState() => _ForgotPasswordSheetState();
}

class _ForgotPasswordSheetState extends ConsumerState<_ForgotPasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await ref.read(authProvider.notifier).forgotPassword(_email.text.trim());
    if (!mounted) return;
    Navigator.pop(context);
    showAppSnackBar(
      context,
      'Link reset password sudah dikirim ke ${_email.text.trim()}',
      type: SnackType.success,
    );
  }

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSizes.pagePadding,
        0,
        AppSizes.pagePadding,
        MediaQuery.viewInsetsOf(context).bottom + AppSizes.s24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.15),
                borderRadius: AppSizes.radius16,
              ),
              child: const Icon(Icons.lock_reset_rounded, color: AppColors.primary, size: 28),
            ),
            Gap.h16,
            Text('Lupa Password?', style: AppTextStyles.headlineSmall.copyWith(color: p.textPrimary)),
            Gap.h8,
            Text(
              'Masukkan email yang terdaftar. Kami akan mengirimkan link untuk mengatur ulang password.',
              style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
            ),
            Gap.h24,
            AppTextField(
              controller: _email,
              hint: 'nama@email.com',
              prefixIcon: Icons.mail_outline_rounded,
              keyboardType: TextInputType.emailAddress,
              validator: Validators.email,
            ),
            Gap.h24,
            AppButton(label: 'Kirim Link Reset', isLoading: _loading, onPressed: _submit),
          ],
        ),
      ),
    );
  }
}
