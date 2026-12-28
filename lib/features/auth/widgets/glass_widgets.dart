// =====================================================================
// glass_widgets.dart — komponen visual halaman login (glassmorphism)
// GalaxyBackground, GlassCard, AuthSwitcher, GlassThemeToggle
// =====================================================================

import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_assets.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Foto latar + tint sesuai tema.
class GalaxyBackground extends StatelessWidget {
  const GalaxyBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;
    return Stack(
      fit: StackFit.expand,
      children: [
        // 👇 GANTI SUMBER GAMBAR DI AppAssets.loginBackground 👇
        Image(
          image: const NetworkImage(AppAssets.loginBackground),
          fit: BoxFit.cover,
          // Offline / gagal muat: gradien halus sesuai tema, bukan error merah.
          errorBuilder: (context, _, _) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? const [
                          AppColors.deepSpace,
                          AppColors.nightSky,
                          AppColors.cosmicIndigo,
                        ]
                      : const [
                          LightColors.sageDeep,
                          LightColors.sageGreen,
                          LightColors.sunriseYellow,
                        ],
                ),
              ),
            );
          },
        ),
        AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          color: p.overlay,
        ),
        child,
      ],
    );
  }
}

/// Kartu kaca blur; lebarnya menyesuaikan layar sempit.
class GlassCard extends StatelessWidget {
  const GlassCard({super.key, required this.child, this.maxWidth = 380});

  final Widget child;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;
    final available = MediaQuery.sizeOf(context).width - 32;
    final width = available < maxWidth ? available : maxWidth;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 400),
          width: width,
          padding: EdgeInsets.all(width < 340 ? 20 : 32),
          decoration: BoxDecoration(
            color: p.card,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.border, width: 1.5),
            boxShadow: [
              BoxShadow(color: p.glowA, blurRadius: 40, spreadRadius: 2),
              BoxShadow(color: p.glowB, blurRadius: 60, spreadRadius: -10),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Geser vertikal Login <-> Sign Up. Form yang tersembunyi dimatikan
/// fokus & sentuhannya supaya Tab / tap tidak "bocor" ke form tak terlihat.
class AuthSwitcher extends StatelessWidget {
  const AuthSwitcher({
    super.key,
    required this.showSignIn,
    required this.signIn,
    required this.signUp,
    required this.slotHeight,
  });

  final bool showSignIn;
  final Widget signIn;
  final Widget signUp;
  final double slotHeight;

  static const _duration = Duration(milliseconds: 1000);
  static const _curve = Curves.easeInOut;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: SizedBox(
        height: slotHeight,
        child: Stack(
          children: [
            AnimatedPositioned(
              duration: _duration,
              curve: _curve,
              top: showSignIn ? 0 : -slotHeight,
              left: 0,
              right: 0,
              height: slotHeight,
              child: ExcludeFocus(
                excluding: !showSignIn,
                child: IgnorePointer(ignoring: !showSignIn, child: signIn),
              ),
            ),
            AnimatedPositioned(
              duration: _duration,
              curve: _curve,
              top: showSignIn ? slotHeight : 0,
              left: 0,
              right: 0,
              height: slotHeight,
              child: ExcludeFocus(
                excluding: showSignIn,
                child: IgnorePointer(ignoring: showSignIn, child: signUp),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Saklar Dark / Light (pojok kiri atas halaman login).
class GlassThemeToggle extends StatelessWidget {
  const GlassThemeToggle({super.key, required this.isDark, required this.onTap});

  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;
    const duration = Duration(milliseconds: 300);

    return Tooltip(
      message: isDark ? 'Ganti ke Light theme' : 'Ganti ke Dark theme',
      child: GestureDetector(
        onTap: onTap,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(30),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: AnimatedContainer(
              duration: duration,
              width: 76,
              height: 38,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: p.card,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: p.border, width: 1.5),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Icon(Icons.light_mode_rounded,
                              size: 16, color: p.textSoft),
                          Icon(Icons.dark_mode_rounded,
                              size: 16, color: p.textSoft),
                        ],
                      ),
                    ),
                  ),
                  AnimatedAlign(
                    duration: duration,
                    curve: Curves.easeInOut,
                    alignment:
                        isDark ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: p.accent,
                        boxShadow: [
                          BoxShadow(
                            color: p.accent.withValues(alpha: 0.55),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Icon(
                        isDark
                            ? Icons.dark_mode_rounded
                            : Icons.light_mode_rounded,
                        size: 16,
                        color: p.ink,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
