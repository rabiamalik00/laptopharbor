import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../providers/auth_provider.dart';
import '../widgets/bottom_nav.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';

class AppRouterScreen extends StatelessWidget {
  const AppRouterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    return FutureBuilder<bool>(
      future: _isOnboardingDone(),
      builder: (context, snapshot) {
        if (!snapshot.hasData || auth.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.data == false) {
          return const OnboardingScreen();
        }
        if (auth.isLoggedIn) {
          return const BottomNav();
        }
        return const LoginScreen();
      },
    );
  }

  Future<bool> _isOnboardingDone() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('onboarding_done') ?? false;
  }
}
