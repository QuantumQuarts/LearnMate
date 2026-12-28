// =====================================================================
// register_form.dart — simpan akun ke "database", lalu masuk dashboard
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/models/user_model.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'auth_inputs.dart';

class RegisterForm extends StatefulWidget {
  const RegisterForm({super.key, required this.onSwitch});

  final VoidCallback onSwitch;

  @override
  State<RegisterForm> createState() => _RegisterFormState();
}

class _RegisterFormState extends State<RegisterForm> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  LearningLevel _level = LearningLevel.pemula; // kontrol seleksi (chip)
  bool _agree = false; // kontrol checkbox
  bool _termsError = false;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return;

    final formOk = _formKey.currentState!.validate();
    setState(() => _termsError = !_agree);
    if (!formOk || !_agree) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await authProvider.register(
        name: _name.text,
        email: _email.text,
        password: _password.text,
        level: _level,
      );
      if (!mounted) return;
      enterApp(
        context,
        'Akun berhasil dibuat. Selamat datang, ${authProvider.currentUser!.name}!',
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.glass;

    return AuthForm(
      title: 'Sign Up',
      formKey: _formKey,
      children: [
        ErrorBanner(message: _error),
        GlassTextField(
          label: 'Username',
          controller: _name,
          textInputAction: TextInputAction.next,
          prefixIcon: Icons.person_outline_rounded,
          validator: Validators.username,
        ),
        GlassTextField(
          label: 'Email',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.next,
          prefixIcon: Icons.alternate_email_rounded,
          validator: Validators.email,
        ),
        GlassTextField(
          label: 'Password',
          controller: _password,
          obscure: true,
          textInputAction: TextInputAction.done,
          prefixIcon: Icons.lock_outline_rounded,
          validator: Validators.password,
          onSubmitted: (_) => _submit(),
        ),
        LevelSelector(
          value: _level,
          onChanged: (v) => setState(() => _level = v),
        ),
        const SizedBox(height: 8),
        AuthCheckboxRow(
          label: 'I agree to the terms & conditions',
          value: _agree,
          errorText: _termsError ? 'Centang dulu untuk melanjutkan' : null,
          onChanged: (v) => setState(() {
            _agree = v;
            if (v) _termsError = false;
          }),
        ),
        const SizedBox(height: 14),
        GlowButton(
          label: 'Sign Up',
          color: p.signUpButton,
          loading: _loading,
          onTap: _submit,
        ),
        const SizedBox(height: 8),
        FooterLink(
          prefix: 'Already have an account? ',
          linkText: 'Sign In',
          linkColor: p.link,
          onTap: _loading ? null : widget.onSwitch,
        ),
      ],
    );
  }
}
