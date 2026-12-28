// =====================================================================
// custom_text_field.dart — input teks umum (dengan validasi)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';
import '../theme/app_theme.dart';

class CustomTextField extends StatelessWidget {
  const CustomTextField({
    super.key,
    required this.label,
    this.controller,
    this.validator,
    this.keyboardType,
    this.textInputAction,
    this.maxLines = 1,
    this.maxLength,
    this.enabled = true,
    this.prefixIcon,
    this.helperText,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController? controller;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final int maxLines;
  final int? maxLength;
  final bool enabled;
  final IconData? prefixIcon;
  final String? helperText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  OutlineInputBorder _border(Color color, [double width = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
      borderSide: BorderSide(color: color, width: width),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.cc;

    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      maxLines: maxLines,
      maxLength: maxLength,
      enabled: enabled,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: TextStyle(color: c.textPrimary),
      cursorColor: c.accent,
      decoration: InputDecoration(
        labelText: label,
        helperText: helperText,
        labelStyle: TextStyle(color: c.textSecondary),
        floatingLabelStyle: TextStyle(color: context.tone),
        helperStyle: TextStyle(color: c.textSecondary),
        prefixIcon: prefixIcon == null
            ? null
            : Icon(prefixIcon, size: 20, color: c.textSecondary),
        filled: true,
        fillColor: enabled ? c.cardColor : c.emptyBg,
        border: _border(c.cardBorder),
        enabledBorder: _border(c.cardBorder),
        disabledBorder: _border(c.cardBorder),
        focusedBorder: _border(c.accent, 2),
      ),
    );
  }
}
