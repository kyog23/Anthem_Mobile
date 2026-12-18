import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_background.dart';
import '../../../../core/widgets/pressable_scale.dart';
import '../../../../mock/mock_data.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/forgot_password_sheet.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).login(
            email: _email.text.trim(),
            password: _password.text,
          );
      if (mounted) context.go(RoutePaths.home);
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _fillDemo() {
    _email.text = MockData.demoUser.email;
    _password.text = MockData.demoPassword;
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: GradientBackground(
        intensity: 0.72,
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePadding,
                vertical: AppSizes.s20,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSizes.s40).clamp(0, double.infinity),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Gap.h8,
                        const AuthHeader(
                          title: 'Masuk ke Akunmu',
                          subtitle:
                              'Kelola e-ticket, pantau jadwal konser terbaru, dan checkout lebih cepat.',
                        ),
                        Gap.h24,

                        // Form Card Utama
                        Container(
                          padding: const EdgeInsets.all(AppSizes.s20),
                          decoration: BoxDecoration(
                            color: p.surface.withValues(alpha: context.isDark ? 0.90 : 0.98),
                            borderRadius: AppSizes.radius24,
                            border: Border.all(color: p.border),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.black.withValues(
                                  alpha: context.isDark ? 0.28 : 0.06,
                                ),
                                blurRadius: 24,
                                offset: const Offset(0, 12),
                              ),
                            ],
                          ),
                          child: Form(
                            key: _formKey,
                            child: AutofillGroup(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  AppTextField(
                                    controller: _email,
                                    label: 'Email',
                                    hint: 'nama@email.com',
                                    prefixIcon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    validator: Validators.email,
                                  ),
                                  Gap.h16,
                                  AppTextField(
                                    controller: _password,
                                    label: 'Password',
                                    hint: 'Masukkan password',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    isPassword: true,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [AutofillHints.password],
                                    validator: Validators.password,
                                    onSubmitted: (_) => _submit(),
                                  ),
                                  Gap.h8,
                                  Align(
                                    alignment: Alignment.centerRight,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                          vertical: 6,
                                        ),
                                        minimumSize: Size.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      ),
                                      onPressed: () => showForgotPasswordSheet(context),
                                      child: Text(
                                        'Lupa password?',
                                        style: AppTextStyles.labelMedium.copyWith(
                                          color: AppColors.secondary,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Gap.h16,
                                  AppButton(
                                    label: 'Masuk',
                                    height: 52,
                                    isLoading: _loading,
                                    onPressed: _submit,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Quick-fill Akun Demo (hanya tampil saat mode mock)
                        if (Env.useMock) ...[
                          Gap.h16,
                          PressableScale(
                            onTap: _fillDemo,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: AppSizes.s16,
                                vertical: AppSizes.s12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.08),
                                borderRadius: const BorderRadius.all(Radius.circular(14)),
                                border: Border.all(
                                  color: AppColors.primary.withValues(alpha: 0.22),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(alpha: 0.14),
                                      borderRadius: AppSizes.radius12,
                                    ),
                                    child: const Icon(
                                      Icons.bolt_rounded,
                                      color: AppColors.accent,
                                      size: 18,
                                    ),
                                  ),
                                  Gap.w12,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Akses Cepat Akun Demo',
                                          style: AppTextStyles.labelSmall.copyWith(
                                            color: p.textPrimary,
                                            fontSize: 12,
                                          ),
                                        ),
                                        const SizedBox(height: 1),
                                        Text(
                                          '${MockData.demoUser.email} • ${MockData.demoPassword}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.bodySmall.copyWith(
                                            color: p.textSecondary,
                                            fontSize: 11.5,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Gap.w8,
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.accent.withValues(alpha: 0.15),
                                      borderRadius: AppSizes.radiusFull,
                                    ),
                                    child: Text(
                                      'Isi',
                                      style: AppTextStyles.labelSmall.copyWith(
                                        color: AppColors.accent,
                                        fontSize: 11.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    // Footer Daftar
                    Padding(
                      padding: const EdgeInsets.only(top: AppSizes.s24, bottom: AppSizes.s8),
                      child: Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            'Belum punya akun? ',
                            style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
                          ),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push(RoutePaths.register),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Text(
                                'Daftar Sekarang',
                                style: AppTextStyles.labelLarge.copyWith(
                                  color: AppColors.secondary,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
