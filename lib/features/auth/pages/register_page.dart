// =====================================================================
// register_page.dart — membuka halaman auth langsung di form Sign Up
// (route '/register'). Animasi geser ke Login tetap tersedia.
// =====================================================================

import 'package:material_ui/material_ui.dart';

import 'login_page.dart';

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) => const LoginPage(startOnSignUp: true);
}
