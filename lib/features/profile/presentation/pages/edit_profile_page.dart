import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_text_field.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class EditProfilePage extends ConsumerStatefulWidget {
  const EditProfilePage({super.key});

  @override
  ConsumerState<EditProfilePage> createState() => _EditProfilePageState();
}

class _EditProfilePageState extends ConsumerState<EditProfilePage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _phone;
  bool _saving = false;

  bool get _canEdit => Env.useMock;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).user;
    _name = TextEditingController(text: user?.fullName ?? '');
    _email = TextEditingController(text: user?.email ?? '');
    _phone = TextEditingController(text: user?.phone ?? '');
  }

  Future<void> _save() async {
    if (!_canEdit) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      await ref.read(authProvider.notifier).updateProfile(
            fullName: _name.text.trim(),
            phone: _phone.text.trim(),
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Profil berhasil diperbarui', type: SnackType.success);
      context.pop();
    } catch (e) {
      if (mounted) showAppSnackBar(context, e.toString(), type: SnackType.error);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Informasi Profil'),
        leading: Center(
          child: AppIconButton(
            icon: Icons.arrow_back_rounded,
            size: 40,
            onTap: () => context.pop(),
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSizes.pagePadding),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              if (!_canEdit) ...[
                Container(
                  padding: const EdgeInsets.all(AppSizes.s12),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.12),
                    borderRadius: const BorderRadius.all(Radius.circular(14)),
                    border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.info, size: 20),
                      Gap.w12,
                      Expanded(
                        child: Text(
                          'Data profil diambil dari server Aftertix. Fitur ubah profil akan aktif saat endpoint update tersedia.',
                          style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                        ),
                      ),
                    ],
                  ),
                ),
                Gap.h20,
              ],
              AppTextField(
                controller: _name,
                label: 'Nama Lengkap',
                hint: 'Nama sesuai KTP',
                prefixIcon: Icons.person_outline_rounded,
                textCapitalization: TextCapitalization.words,
                enabled: _canEdit,
                validator: Validators.name,
              ),
              Gap.h20,
              AppTextField(
                controller: _email,
                label: 'Email',
                prefixIcon: Icons.mail_outline_rounded,
                enabled: false,
              ),
              Gap.h20,
              AppTextField(
                controller: _phone,
                label: 'Nomor HP',
                hint: '0812xxxxxxxx',
                prefixIcon: Icons.phone_iphone_rounded,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9+]'))],
                maxLength: 15,
                enabled: _canEdit,
                validator: Validators.phone,
              ),
              if (_canEdit) ...[
                Gap.h32,
                AppButton(label: 'Simpan Perubahan', isLoading: _saving, onPressed: _save),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
