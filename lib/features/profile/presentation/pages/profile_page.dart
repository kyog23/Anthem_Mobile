import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_sizes.dart';
import '../../../../core/constants/app_text_styles.dart';
import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_palette.dart';
import '../../../../core/theme/theme_provider.dart';
import '../../../../core/utils/snackbar.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_network_image.dart';
import '../../../../core/widgets/glass_card.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../booking/data/models/booking_model.dart';
import '../../../booking/presentation/providers/booking_providers.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  String _language = 'Bahasa Indonesia';

  Future<void> _confirmLogout() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Keluar dari Aftertix?'),
        content: const Text('Kamu harus masuk lagi untuk melihat e-ticket dan membeli tiket.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Batal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Keluar', style: TextStyle(color: AppColors.error)),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ref.read(authProvider.notifier).logout();
    if (mounted) context.go(RoutePaths.login);
  }

  void _showSavedPayments() {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.s32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Metode Pembayaran Tersimpan',
              style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary),
            ),
            Gap.h16,
            _SavedMethodItem(
              icon: Icons.account_balance_wallet_rounded,
              color: AppColors.accent,
              title: 'GoPay',
              subtitle: '0812••••7890 • Terhubung',
            ),
            Gap.h12,
            _SavedMethodItem(
              icon: Icons.credit_card_rounded,
              color: AppColors.primary,
              title: 'Visa Debit',
              subtitle: '•••• •••• •••• 4242',
            ),
            Gap.h20,
            AppButton.outline(
              label: 'Tambah Metode Pembayaran',
              icon: Icons.add_rounded,
              onPressed: () {
                Navigator.pop(context);
                showAppSnackBar(context, 'Fitur tambah kartu akan aktif setelah integrasi backend');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showLanguagePicker() {
    final p = context.palette;
    showModalBottomSheet<void>(
      context: context,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.s24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Bahasa', style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary)),
            Gap.h12,
            for (final lang in ['Bahasa Indonesia', 'English'])
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(lang, style: AppTextStyles.bodyLarge.copyWith(color: p.textPrimary)),
                trailing: _language == lang
                    ? const Icon(Icons.check_circle_rounded, color: AppColors.secondary)
                    : null,
                onTap: () {
                  setState(() => _language = lang);
                  Navigator.pop(context);
                  showAppSnackBar(context, 'Bahasa diatur ke $lang');
                },
              ),
          ],
        ),
      ),
    );
  }

  void _showHelpSheet() {
    final p = context.palette;
    const faqs = [
      (
        'Bagaimana cara menggunakan e-ticket?',
        'Buka menu Tiket Saya, pilih tiket aktif, lalu tunjukkan QR Code dan KTP asli kepada petugas di gate masuk.'
      ),
      (
        'Apakah tiket bisa di-refund?',
        'Tiket yang sudah dibeli tidak dapat dikembalikan kecuali konser dibatalkan secara resmi oleh promotor.'
      ),
      (
        'Berapa maksimal pembelian tiket?',
        'Setiap akun dapat membeli maksimal 4 tiket untuk satu konser yang sama.'
      ),
    ];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSizes.pagePadding,
          0,
          AppSizes.pagePadding,
          AppSizes.s32,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Bantuan & FAQ', style: AppTextStyles.titleLarge.copyWith(color: p.textPrimary)),
            Gap.h12,
            for (final (q, a) in faqs)
              ExpansionTile(
                tilePadding: EdgeInsets.zero,
                title: Text(q, style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary)),
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSizes.s12),
                    child: Text(a, style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary)),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final user = ref.watch(authProvider).user;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final bookings = ref.watch(myBookingsProvider).value ?? [];
    final activeCount = bookings.where((b) => b.status == BookingStatus.paid).length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.pagePadding,
            AppSizes.s16,
            AppSizes.pagePadding,
            110,
          ),
          children: [
            Text(
              'Profil',
              style: AppTextStyles.headlineMedium.copyWith(color: p.textPrimary),
            ),
            Gap.h20,

            // Kartu Header Profil
            Container(
              padding: const EdgeInsets.all(AppSizes.s20),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: AppSizes.radius24,
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      color: AppColors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: user?.avatarUrl != null
                          ? AppNetworkImage(url: user!.avatarUrl!, width: 62, height: 62)
                          : Container(
                              width: 62,
                              height: 62,
                              color: AppColors.darkSurface,
                              alignment: Alignment.center,
                              child: Text(
                                user?.initials ?? 'A',
                                style: AppTextStyles.headlineSmall.copyWith(color: AppColors.white),
                              ),
                            ),
                    ),
                  ),
                  Gap.w16,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.fullName ?? 'Pengguna Aftertix',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.titleLarge.copyWith(color: AppColors.white),
                        ),
                        Gap.h4,
                        Text(
                          user?.email ?? '-',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.white.withValues(alpha: 0.85),
                          ),
                        ),
                        if ((user?.phone ?? '').isNotEmpty) ...[
                          Gap.h4,
                          Text(
                            user!.phone,
                            style: AppTextStyles.labelSmall.copyWith(
                              color: AppColors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Gap.h16,

            // Statistik Singkat
            Row(
              children: [
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$activeCount',
                          style: AppTextStyles.headlineMedium.copyWith(color: AppColors.accent),
                        ),
                        Gap.h4,
                        Text(
                          'Tiket Aktif',
                          style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
                Gap.w12,
                Expanded(
                  child: AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${bookings.length}',
                          style: AppTextStyles.headlineMedium.copyWith(color: AppColors.secondary),
                        ),
                        Gap.h4,
                        Text(
                          'Total Transaksi',
                          style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Gap.h24,

            // Menu Akun
            Text('Akun & Preferensi', style: AppTextStyles.titleSmall.copyWith(color: p.textMuted)),
            Gap.h12,
            AppCard(
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  _MenuTile(
                    icon: Icons.person_outline_rounded,
                    title: 'Edit Profil',
                    onTap: () => context.push(RoutePaths.editProfile),
                  ),
                  const Divider(),
                  _MenuTile(
                    icon: Icons.receipt_long_rounded,
                    title: 'Riwayat Transaksi',
                    onTap: () => context.go(RoutePaths.bookings),
                  ),
                  const Divider(),
                  _MenuTile(
                    icon: Icons.credit_card_rounded,
                    title: 'Metode Pembayaran Tersimpan',
                    onTap: _showSavedPayments,
                  ),
                  const Divider(),
                  _MenuTile(
                    icon: Icons.language_rounded,
                    title: 'Bahasa',
                    trailingText: _language,
                    onTap: _showLanguagePicker,
                  ),
                  const Divider(),
                  ListTile(
                    leading: _MenuIcon(icon: Icons.dark_mode_rounded),
                    title: Text(
                      'Mode Gelap',
                      style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary),
                    ),
                    trailing: Switch(
                      value: isDark,
                      onChanged: (v) => ref.read(themeModeProvider.notifier).setDark(v),
                    ),
                  ),
                  const Divider(),
                  _MenuTile(
                    icon: Icons.help_outline_rounded,
                    title: 'Bantuan & FAQ',
                    onTap: _showHelpSheet,
                  ),
                ],
              ),
            ),
            Gap.h24,

            // Logout
            AppButton(
              label: 'Keluar',
              icon: Icons.logout_rounded,
              variant: AppButtonVariant.danger,
              onPressed: _confirmLogout,
            ),
            Gap.h16,
            Center(
              child: Text(
                'Aftertix v1.0.0',
                style: AppTextStyles.labelSmall.copyWith(color: p.textMuted),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailingText,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;
  final String? trailingText;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ListTile(
      onTap: onTap,
      leading: _MenuIcon(icon: icon),
      title: Text(title, style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null) ...[
            Text(trailingText!, style: AppTextStyles.bodySmall.copyWith(color: p.textMuted)),
            Gap.w4,
          ],
          Icon(Icons.chevron_right_rounded, color: p.textMuted),
        ],
      ),
    );
  }
}

class _MenuIcon extends StatelessWidget {
  const _MenuIcon({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.14),
        borderRadius: AppSizes.radius12,
      ),
      child: Icon(icon, color: AppColors.primary, size: 20),
    );
  }
}

class _SavedMethodItem extends StatelessWidget {
  const _SavedMethodItem({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(AppSizes.s16),
      decoration: BoxDecoration(
        color: p.surfaceAlt,
        borderRadius: AppSizes.radius16,
        border: Border.all(color: p.border),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: AppSizes.radius12,
            ),
            child: Icon(icon, color: color),
          ),
          Gap.w12,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.titleSmall.copyWith(color: p.textPrimary)),
                Text(subtitle, style: AppTextStyles.bodySmall.copyWith(color: p.textSecondary)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
