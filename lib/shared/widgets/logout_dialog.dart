// =====================================================================
// logout_dialog.dart — konfirmasi keluar, lalu kembali ke halaman login
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../app/routes/app_routes.dart';
import '../../features/auth/providers/auth_provider.dart';

Future<void> confirmLogout(BuildContext context) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Keluar dari LearnMate?'),
      content:
          const Text('Kamu bisa login lagi kapan saja dengan akun yang sama.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: const Text('Keluar'),
        ),
      ],
    ),
  );
  if (ok != true || !context.mounted) return;

  authProvider.logout();
  // Kosongkan seluruh tumpukan halaman, sisakan halaman login.
  Navigator.of(context)
      .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
}
