// =====================================================================
// profile_menu.dart — menu pengaturan akun
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../shared/widgets/logout_dialog.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key, required this.onEditProfile});

  final VoidCallback onEditProfile;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Material sebagai kanvas ink: efek sentuh ListTile terlihat di atas
    // warna kartu (bukan tertutup).
    return Material(
      color: c.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: BorderSide(color: c.cardBorder),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Icon(Icons.edit_rounded, color: context.tone),
            title: Text('Edit profil', style: TextStyle(color: c.textPrimary)),
            subtitle: Text('Nama, bio, avatar, dan level belajar',
                style: TextStyle(color: c.textSecondary, fontSize: 12)),
            trailing: Icon(Icons.chevron_right_rounded, color: c.textSecondary),
            onTap: onEditProfile,
          ),
          Divider(height: 1, color: c.cardBorder),
          ListTile(
            leading: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: context.tone,
            ),
            title: Text('Mode gelap', style: TextStyle(color: c.textPrimary)),
            trailing: Switch(
              value: isDark,
              onChanged: (_) => themeController.toggle(),
            ),
            onTap: themeController.toggle,
          ),
          Divider(height: 1, color: c.cardBorder),
          ListTile(
            leading: Icon(Icons.logout_rounded, color: context.cs.error),
            title: Text('Keluar', style: TextStyle(color: context.cs.error)),
            onTap: () => confirmLogout(context),
          ),
        ],
      ),
    );
  }
}
