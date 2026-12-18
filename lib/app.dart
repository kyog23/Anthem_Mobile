import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/config/env.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';

class AnthemApp extends ConsumerWidget {
  const AnthemApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: Env.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        if (child == null) return const SizedBox.shrink();
        return LayoutBuilder(
          builder: (context, constraints) {
            // Pada layar HP (<= 520px), tampil penuh. Di desktop/web lebar,
            // bingkai proporsi aplikasi mobile agar layout rapi dan natural.
            if (constraints.maxWidth <= 520) return child;
            final isDark = Theme.of(context).brightness == Brightness.dark;
            const frameWidth = 430.0;
            return ColoredBox(
              color: isDark ? const Color(0xFF07070B) : const Color(0xFFE9E7F2),
              child: Center(
                child: Container(
                  width: frameWidth,
                  height: constraints.maxHeight,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    border: Border.symmetric(
                      vertical: BorderSide(
                        color: isDark
                            ? const Color(0xFF232333)
                            : const Color(0xFFD5D2E4),
                      ),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: isDark ? 0.55 : 0.14),
                        blurRadius: 48,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: MediaQuery(
                    data: MediaQuery.of(context).copyWith(
                      size: Size(frameWidth, constraints.maxHeight),
                    ),
                    child: child,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
