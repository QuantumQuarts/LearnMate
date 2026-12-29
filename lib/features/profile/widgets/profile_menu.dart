// =====================================================================
// profile_menu.dart — menu pengaturan akun
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/logout_dialog.dart';

class ProfileMenu extends StatelessWidget {
  const ProfileMenu({super.key});

  @override
  Widget build(BuildContext context) {
    // Material sebagai kanvas ink: efek sentuh ListTile terlihat di atas
    // warna kartu (bukan tertutup).
    return Material(
      color: context.cc.cardColor,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
        side: BorderSide(color: context.cc.cardBorder),
      ),
      child: ListTile(
        leading: Icon(Icons.logout_rounded, color: context.cs.error),
        title: Text('Keluar', style: TextStyle(color: context.cs.error)),
        onTap: () => confirmLogout(context),
      ),
    );
  }
}
