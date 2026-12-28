// =====================================================================
// auth_inputs.dart — input & tombol bergaya kaca untuk Login / Sign Up
// AuthForm, ErrorBanner, GlassTextField, LevelSelector, AuthCheckboxRow,
// GlowButton, FooterLink, + enterApp (navigasi ke dashboard)
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../app/routes/app_routes.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/models/user_model.dart';

/// Masuk ke aplikasi setelah login / sign up berhasil.
/// pushReplacementNamed: halaman login DIGANTI, jadi tombol Back tidak
/// membawa pengguna kembali ke form login.
void enterApp(BuildContext context, String message) {
  final messenger = ScaffoldMessenger.of(context);
  Navigator.of(context).pushReplacementNamed(AppRoutes.dashboard);
  messenger.showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}

/// Kerangka form (judul + Form + isi), dipusatkan di dalam slot.
class AuthForm extends StatelessWidget {
  const AuthForm({
    super.key,
    required this.title,
    required this.formKey,
    required this.children,
  });

  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;

    // minHeight = tinggi slot + Center -> konten di tengah vertikal;
    // kalau layar terlalu kecil tetap bisa di-scroll.
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                        color: p.text,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ...children,
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Pesan gagal login/sign up, muncul dengan animasi ukuran.
class ErrorBanner extends StatelessWidget {
  const ErrorBanner({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;
    final error = context.cs.error;

    return AnimatedSize(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      alignment: Alignment.topCenter,
      child: message == null
          ? const SizedBox(width: double.infinity)
          : Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: error.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: error.withValues(alpha: 0.6)),
              ),
              child: Row(
                children: [
                  Icon(Icons.error_outline_rounded, size: 18, color: error),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message!,
                      style: TextStyle(color: p.text, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

/// TextFormField dengan validasi & tombol lihat password.
/// StatefulWidget karena menyimpan state "password disembunyikan?".
class GlassTextField extends StatefulWidget {
  const GlassTextField({
    super.key,
    required this.label,
    this.controller,
    this.obscure = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction,
    this.validator,
    this.onSubmitted,
    this.prefixIcon,
  });

  final String label;
  final TextEditingController? controller;
  final bool obscure;
  final TextInputType keyboardType;
  final TextInputAction? textInputAction;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onSubmitted;
  final IconData? prefixIcon;

  @override
  State<GlassTextField> createState() => _GlassTextFieldState();
}

class _GlassTextFieldState extends State<GlassTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;
    final error = context.cs.error;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: TextFormField(
        controller: widget.controller,
        obscureText: _hidden,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        validator: widget.validator,
        onFieldSubmitted: widget.onSubmitted,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        style: TextStyle(color: p.text, fontSize: 16),
        cursorColor: p.accent,
        decoration: InputDecoration(
          labelText: widget.label,
          labelStyle: TextStyle(color: p.textSoft),
          floatingLabelStyle: TextStyle(color: p.link),
          prefixIcon: widget.prefixIcon == null
              ? null
              : Icon(widget.prefixIcon, size: 20, color: p.textSoft),
          suffixIcon: widget.obscure
              ? IconButton(
                  tooltip:
                      _hidden ? 'Tampilkan password' : 'Sembunyikan password',
                  onPressed: () => setState(() => _hidden = !_hidden),
                  icon: Icon(
                    _hidden
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: p.textSoft,
                  ),
                )
              : null,
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: p.textSoft.withValues(alpha: 0.5)),
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: p.accent, width: 2),
          ),
          errorBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: error),
          ),
          focusedErrorBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: error, width: 2),
          ),
        ),
      ),
    );
  }
}

/// Pilih satu level belajar (ChoiceChip).
class LevelSelector extends StatelessWidget {
  const LevelSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final LearningLevel value;
  final ValueChanged<LearningLevel> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Level belajar',
              style: TextStyle(color: p.textSoft, fontSize: 13)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final level in LearningLevel.values)
                ChoiceChip(
                  label: Text(level.label),
                  selected: level == value,
                  showCheckmark: false,
                  onSelected: (_) => onChanged(level),
                  backgroundColor: Colors.transparent,
                  selectedColor: p.accent,
                  side: BorderSide(color: p.border),
                  labelStyle: TextStyle(
                    fontSize: 13,
                    fontWeight:
                        level == value ? FontWeight.w700 : FontWeight.w500,
                    color: level == value ? p.ink : p.text,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Checkbox terkontrol; seluruh baris bisa di-tap.
class AuthCheckboxRow extends StatelessWidget {
  const AuthCheckboxRow({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;
    final error = context.cs.error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onChanged(!value),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                SizedBox(
                  width: 22,
                  height: 22,
                  child: Checkbox(
                    value: value,
                    activeColor: p.accent,
                    checkColor: p.ink,
                    side: BorderSide(
                      color: errorText != null ? error : p.textSoft,
                      width: 1.5,
                    ),
                    onChanged: (v) => onChanged(v ?? false),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(label,
                      style: TextStyle(color: p.textSoft, fontSize: 13)),
                ),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(left: 30, top: 2),
            child:
                Text(errorText!, style: TextStyle(color: error, fontSize: 12)),
          ),
      ],
    );
  }
}

/// Tombol utama; punya state loading (spinner) dan otomatis nonaktif.
class GlowButton extends StatelessWidget {
  const GlowButton({
    super.key,
    required this.label,
    required this.color,
    required this.onTap,
    this.loading = false,
  });

  final String label;
  final Color color;
  final VoidCallback? onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;

    // teks gelap di atas warna terang, putih di atas warna gelap
    final fg = ThemeData.estimateBrightnessForColor(color) == Brightness.light
        ? p.ink
        : Colors.white;

    return Container(
      width: double.infinity,
      height: 48,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.55),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: loading ? null : onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: fg,
          disabledBackgroundColor: color.withValues(alpha: 0.75),
          disabledForegroundColor: fg,
          elevation: 0,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: loading
              ? SizedBox(
                  key: const ValueKey('loading'),
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.5, color: fg),
                )
              : Text(
                  label,
                  key: const ValueKey('label'),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 16),
                ),
        ),
      ),
    );
  }
}

/// "Don't have an account? Sign Up". onTap null = link nonaktif.
class FooterLink extends StatelessWidget {
  const FooterLink({
    super.key,
    required this.prefix,
    required this.linkText,
    required this.linkColor,
    required this.onTap,
  });

  final String prefix;
  final String linkText;
  final Color linkColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.glass;

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Flexible(
          child: Text(
            prefix,
            style: TextStyle(color: p.textSoft, fontSize: 13),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              linkText,
              style: TextStyle(
                color: onTap == null
                    ? linkColor.withValues(alpha: 0.5)
                    : linkColor,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
