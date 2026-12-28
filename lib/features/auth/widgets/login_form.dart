// =====================================================================
// login_form.dart — email + password -> cek "database" -> dashboard
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/validators.dart';
import '../providers/auth_provider.dart';
import '../services/auth_service.dart';
import 'auth_inputs.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key, required this.onSwitch});

  final VoidCallback onSwitch;

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();

  // Kalau sebelumnya "Remember me" dicentang, email langsung terisi.
  final _email =
      TextEditingController(text: authProvider.rememberedEmail ?? '');
  final _password = TextEditingController();

  bool _remember = authProvider.rememberedEmail != null;
  bool _loading = false;
  String? _error; // pesan gagal dari "server" (email/password salah)

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading) return; // cegah tap ganda
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      await authProvider.login(
        email: _email.text,
        password: _password.text,
        remember: _remember,
      );
      if (!mounted) return;
      enterApp(
        context,
        'Selamat datang kembali, ${authProvider.currentUser!.name}!',
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _loading = false;
      });
    }
  }

  void _fillDemo() {
    _email.text = AuthService.demoEmail;
    _password.text = AuthService.demoPassword;
    setState(() => _error = null);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.glass;

    return AuthForm(
      title: 'Login',
      formKey: _formKey,
      children: [
        ErrorBanner(message: _error),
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
          onSubmitted: (_) => _submit(), // tombol Enter = Login
        ),
        AuthCheckboxRow(
          label: 'Remember me',
          value: _remember,
          onChanged: (v) => setState(() => _remember = v),
        ),
        const SizedBox(height: 14),
        GlowButton(
          label: 'Login',
          color: p.loginButton,
          loading: _loading,
          onTap: _submit,
        ),
        TextButton.icon(
          onPressed: _loading ? null : _fillDemo,
          icon: const Icon(Icons.bolt_rounded, size: 18),
          label: const Text('Isi akun demo'),
          style: TextButton.styleFrom(foregroundColor: p.link),
        ),
        FooterLink(
          prefix: "Don't have an account? ",
          linkText: 'Sign Up',
          linkColor: p.link,
          onTap: _loading ? null : widget.onSwitch,
        ),
      ],
    );
  }
}
