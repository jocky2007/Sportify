import 'dart:async';

import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../services/auth_service.dart';
import '../widgets/sportify_logo.dart';

/// The first screen: animated logo, then automatic move to Login.
///
/// StatefulWidget because it owns an AnimationController and a Timer,
/// which must be created in initState() and cleaned up in dispose().
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// SingleTickerProviderStateMixin gives the AnimationController a "ticker"
// that fires once per frame, which drives the animation.
class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  Timer? _navigationTimer;

  /// initState() runs ONCE when the screen is created.
  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    // Fade from invisible (0) to fully visible (1).
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );

    // Grow from 60% to 100% size with a small "bounce".
    _scaleAnimation = Tween<double>(begin: 0.6, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();

    // After ~3 seconds, replace the splash with the Login screen.
    // pushReplacementNamed removes the splash, so Back will not return here.
    _navigationTimer = Timer(AppConstants.splashDuration, _goToNextScreen);
  }

  /// If the user signed in earlier, go straight to the app; else to Login.
  Future<void> _goToNextScreen() async {
    final bool isSignedIn = await AuthService.restoreSession();
    if (!mounted) {
      return;
    }
    Navigator.pushReplacementNamed(
      context,
      isSignedIn ? AppConstants.mainRoute : AppConstants.loginRoute,
    );
  }

  /// dispose() runs when the screen is removed. Free resources here to avoid
  /// memory leaks.
  @override
  void dispose() {
    _navigationTimer?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;
    // Logo size adapts to the screen: 32% of width, between 100 and 160.
    final double logoSize = (screenWidth * 0.32).clamp(100.0, 160.0).toDouble();

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          // Subtle radial glow behind the logo.
          gradient: RadialGradient(
            center: Alignment(0, -0.15),
            radius: 0.9,
            colors: [Color(0xFF0E2A22), AppColors.background],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Expanded pushes the loader to the bottom of the screen.
              Expanded(
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: ScaleTransition(
                    scale: _scaleAnimation,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SportifyLogo(size: logoSize),
                        const SizedBox(height: 32),
                        SportifyWordmark(fontSize: logoSize * 0.28),
                        const SizedBox(height: 12),
                        const Text(
                          AppConstants.tagline,
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 48),
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.accent,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
