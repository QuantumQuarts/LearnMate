// =====================================================================
// custom_button.dart — tombol umum (filled / outlined) dengan state loading
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

class CustomButton extends StatelessWidget {
  const CustomButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.outlined = false,
    this.expand = true,
  });

  final String label;

  /// null = tombol nonaktif.
  final VoidCallback? onPressed;
  final IconData? icon;

  /// true = tampilkan spinner dan nonaktifkan tombol (cegah tap ganda).
  final bool loading;
  final bool outlined;

  /// true = selebar induknya.
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final fg = outlined ? c.textPrimary : c.onAccent;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );
    const minSize = Size(0, AppSpacing.minTap);

    final content = loading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
              Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
            ],
          );

    final VoidCallback? action = loading ? null : onPressed;

    final Widget button = outlined
        ? OutlinedButton(
            onPressed: action,
            style: OutlinedButton.styleFrom(
              foregroundColor: c.textPrimary,
              side: BorderSide(color: c.cardBorder),
              minimumSize: minSize,
              shape: shape,
            ),
            child: content,
          )
        : FilledButton(
            onPressed: action,
            style: FilledButton.styleFrom(
              backgroundColor: c.accent,
              foregroundColor: c.onAccent,
              disabledBackgroundColor: c.accent.withAlpha(150),
              disabledForegroundColor: c.onAccent,
              minimumSize: minSize,
              shape: shape,
            ),
            child: content,
          );

    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
