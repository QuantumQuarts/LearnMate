// =====================================================================
// login_page.dart — halaman Login + Sign Up (geser vertikal)
// State di sini hanya satu: form mana yang tampil.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/theme_controller.dart';
import '../widgets/glass_widgets.dart';
import '../widgets/login_form.dart';
import '../widgets/register_form.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, this.startOnSignUp = false});

  /// true = langsung menampilkan form Sign Up (dipakai RegisterPage).
  final bool startOnSignUp;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  late bool _showSignIn = !widget.startOnSignUp;

  void _switchForm() {
    FocusScope.of(context).unfocus(); // tutup keyboard saat berpindah form
    setState(() => _showSignIn = !_showSignIn);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // sizeOf tidak terpengaruh keyboard, jadi tinggi slot tidak "loncat".
    final screenHeight = MediaQuery.sizeOf(context).height;
    final slotHeight = (screenHeight - 220).clamp(420.0, 560.0).toDouble();

    return Scaffold(
      body: GalaxyBackground(
        child: Stack(
          children: [
            SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  // Bisa di-scroll (layar pendek / keyboard terbuka); kartu
                  // tetap di tengah kalau ruang cukup.
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints:
                          BoxConstraints(minHeight: constraints.maxHeight),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 72),
                          child: GlassCard(
                            child: AuthSwitcher(
                              showSignIn: _showSignIn,
                              slotHeight: slotHeight,
                              signIn: LoginForm(onSwitch: _switchForm),
                              signUp: RegisterForm(onSwitch: _switchForm),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            // Toggle tema — pojok kiri atas
            Align(
              alignment: Alignment.topLeft,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: GlassThemeToggle(
                    isDark: isDark,
                    onTap: themeController.toggle,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
