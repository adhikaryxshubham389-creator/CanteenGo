import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:canteengomain/providers/auth_provider.dart';
import 'package:canteengomain/core/constants/app_constants.dart';
import 'package:canteengomain/navigation/app_routes.dart';

/// Splash screen - shows app branding and checks authentication
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  /// Set to true to skip auto-navigation (used in tests)
  static bool skipAutoNavigation = false;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Skip auto-navigation during tests to avoid pending timer assertions
    if (!SplashScreen.skipAutoNavigation) {
      _navigateAfterDelay();
    }
  }

  Future<void> _navigateAfterDelay() async {
    await Future.delayed(const Duration(seconds: 3));

    if (!mounted) return;

    final authProvider = context.read<AuthProvider>();
    await authProvider.initialize();

    if (!mounted) return;

    if (authProvider.isAuthenticated) {
      if (authProvider.isStaff) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.staffDashboard);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.home);
      }
    } else {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      final onboardingCompleted = prefs.getBool('onboarding_completed') ?? false;
      if (onboardingCompleted) {
        Navigator.of(context).pushReplacementNamed(AppRoutes.login);
      } else {
        Navigator.of(context).pushReplacementNamed(AppRoutes.onboarding);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppConstants.primaryColor,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: const Center(
                child: Icon(
                  Icons.fastfood,
                  size: 48,
                  color: AppConstants.primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'CanteenGo',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.w700,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              AppConstants.tagline,
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
            const SizedBox(height: 40),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
