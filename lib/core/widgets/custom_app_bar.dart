// =====================================================================
// custom_app_bar.dart — AppBar berwarna sidebar (konsisten di semua halaman)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

class CustomAppBar extends StatelessWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    required this.title,
    this.actions,
    this.compact = false,
  });

  final Widget title;
  final List<Widget>? actions;

  /// true = lebih pendek (mode padat / HP miring).
  final bool compact;

  @override
  Size get preferredSize =>
      Size.fromHeight(compact ? AppSpacing.toolbarDense : kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    return AppBar(
      backgroundColor: c.sidebarBg,
      foregroundColor: c.sidebarText,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      toolbarHeight: preferredSize.height,
      title: title,
      actions: actions,
    );
  }
}
