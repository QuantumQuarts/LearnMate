// =====================================================================
// theme_toggle_button.dart — tombol ganti tema Light/Dark
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../core/theme/theme_controller.dart';

class ThemeToggleButton extends StatelessWidget {
  final Color color;
  const ThemeToggleButton({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return IconButton(
      tooltip: isDark ? 'Mode terang' : 'Mode gelap',
      onPressed: themeController.toggle,
      icon: Icon(
        isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
        color: color,
      ),
    );
  }
}
