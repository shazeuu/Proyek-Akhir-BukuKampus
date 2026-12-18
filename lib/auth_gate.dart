import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'pages/login_page.dart';
import 'pages/main_shell_page.dart';
import 'state/auth_state.dart';

/// Gerbang autentikasi yang mengarahkan pengguna ke [MainShellPage] atau [LoginPage].
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return Selector<AuthState, bool>(
      selector: (context, auth) => auth.isLoggedIn,
      builder: (context, isLoggedIn, child) {
        return isLoggedIn ? const MainShellPage() : const LoginPage();
      },
    );
  }
}
