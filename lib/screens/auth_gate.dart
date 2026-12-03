import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../services/profile_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/page_header.dart';
import 'main_screen.dart';
import 'onboarding_screen.dart';

// No login screen: on first launch the app signs in anonymously so the
// user's data can be stored in Supabase. The session is kept on the device,
// so the same account is used every time the app opens.
// Then shows onboarding if there is no profile yet, otherwise the main app.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<void> _startup = _start();

  Future<void> _start() async {
    final auth = Supabase.instance.client.auth;
    if (auth.currentSession == null) await auth.signInAnonymously();
    await ProfileRepository.instance.load();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _startup,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: AppColors.background,
            body: Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            ),
          );
        }
        if (snapshot.hasError) {
          return _StartupError(
            onRetry: () => setState(() => _startup = _start()),
          );
        }
        return ProfileRepository.instance.profile == null
            ? const OnboardingScreen()
            : const MainScreen();
      },
    );
  }
}

class _StartupError extends StatelessWidget {
  final VoidCallback onRetry;

  const _StartupError({required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: AppColors.textSecondary,
              ),
              const SizedBox(height: 16),
              const Text(
                'Gagal terhubung ke server.\nPeriksa koneksi internetmu.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 15, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 24),
              PrimaryButton(
                label: 'Coba lagi',
                icon: Icons.refresh_rounded,
                onTap: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
