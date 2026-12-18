import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../../core/widgets/gradient_background.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_header.dart';
import '../widgets/password_strength_indicator.dart';

class RegisterPage extends ConsumerStatefulWidget {
  const RegisterPage({super.key});

  @override
  ConsumerState<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends ConsumerState<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agree = false;
  bool _loading = false;

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      showAppSnackBar(context, 'Setujui Syarat & Ketentuan terlebih dahulu', type: SnackType.error);
      return;
    }
    setState(() => _loading = true);
    try {
      await ref.read(authProvider.notifier).register(
            fullName: _name.text.trim(),
            email: _email.text.trim(),
            phone: _phone.text.trim(),
            password: _password.text,
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Akun berhasil dibuat. Selamat datang!', type: SnackType.success);
      context.go(RoutePaths.home);
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _backToLogin() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(RoutePaths.login);
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _phone, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return Scaffold(
      body: GradientBackground(
        intensity: 0.72,
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.pagePadding,
              vertical: AppSizes.s16,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Bar: tombol kembali ke Login + logo ringkas Aftertix
                Row(
                  children: [
                    AppIconButton(
                      icon: Icons.arrow_back_rounded,
                      size: 42,
                      onTap: _backToLogin,
                    ),
                    const Spacer(),
                    const AppLogo(size: 34, textSize: 18),
                  ],
                ),
                Gap.h24,

                const AuthHeader(
                  showLogo: false,
                  title: 'Buat Akun Baru',
                  subtitle:
                      'Daftar gratis untuk akses cepat tiket konser resmi dan promo eksklusif.',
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
                        color: AppColors.black.withValues(alpha: context.isDark ? 0.28 : 0.06),
                        blurRadius: 24,
                        offset: const Offset(0, 12),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          controller: _name,
                          label: 'Nama Lengkap',
                          hint: 'Sesuai kartu identitas (KTP)',
                          prefixIcon: Icons.person_outline_rounded,
                          textCapitalization: TextCapitalization.words,
                          textInputAction: TextInputAction.next,
                          validator: Validators.name,
                        ),
                        Gap.h16,
                        AppTextField(
                          controller: _email,
                          label: 'Email',
                          hint: 'nama@email.com',
                          prefixIcon: Icons.mail_outline_rounded,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.email,
                        ),
                        Gap.h16,
                        AppTextField(
                          controller: _phone,
                          label: 'Nomor HP',
                          hint: '0812xxxxxxxx',
                          prefixIcon: Icons.phone_iphone_rounded,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.next,
                          inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
                          maxLength: 15,
                          validator: Validators.phone,
                        ),
                        Gap.h16,
                        AppTextField(
                          controller: _password,
                          label: 'Password',
                          hint: 'Minimal 8 karakter',
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          validator: Validators.password,
                          onChanged: (_) => setState(() {}),
                        ),
                        PasswordStrengthIndicator(password: _password.text),
                        Gap.h16,
                        AppTextField(
                          controller: _confirm,
                          label: 'Konfirmasi Password',
                          hint: 'Ulangi password',
                          prefixIcon: Icons.lock_outline_rounded,
                          isPassword: true,
                          textInputAction: TextInputAction.done,
                          validator: (v) => Validators.confirmPassword(v, _password.text),
                          onSubmitted: (_) => _submit(),
                        ),
                        Gap.h16,
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: 24,
                              height: 24,
                              child: Checkbox(
                                value: _agree,
                                onChanged: (v) => setState(() => _agree = v ?? false),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text.rich(
                                  TextSpan(
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: p.textSecondary,
                                      height: 1.45,
                                    ),
                                    children: [
                                      const TextSpan(text: 'Saya menyetujui '),
                                      TextSpan(
                                        text: 'Syarat & Ketentuan',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          color: AppColors.secondary,
                                          fontSize: 12,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () => setState(() => _agree = !_agree),
                                      ),
                                      const TextSpan(text: ' serta '),
                                      TextSpan(
                                        text: 'Kebijakan Privasi',
                                        style: AppTextStyles.labelSmall.copyWith(
                                          color: AppColors.secondary,
                                          fontSize: 12,
                                        ),
                                        recognizer: TapGestureRecognizer()
                                          ..onTap = () => setState(() => _agree = !_agree),
                                      ),
                                      const TextSpan(text: ' Aftertix.'),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        Gap.h20,
                        AppButton(
                          label: 'Daftar Sekarang',
                          height: 52,
                          isLoading: _loading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),

                Gap.h24,

                // Footer Masuk
                Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      'Sudah punya akun? ',
                      style: AppTextStyles.bodyMedium.copyWith(color: p.textSecondary),
                    ),
                    GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: _backToLogin,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 4),
                        child: Text(
                          'Masuk',
                          style: AppTextStyles.labelLarge.copyWith(
                            color: AppColors.secondary,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                Gap.h16,
              ],
            ),
          ),
        ),
      ),
    );
  }
}
