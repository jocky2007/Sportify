import 'package:flutter/material.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../services/auth_service.dart';
import '../widgets/sportify_logo.dart';

/// Login screen with form validation and hardcoded demo authentication.
///
/// StatefulWidget because the screen changes: password visibility and the
/// loading spinner on the button.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // GlobalKey gives us access to the Form so we can call validate().
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  // Controllers read the text typed into the fields.
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isPasswordHidden = true; // password hidden by default
  bool _isLoading = false;

  // Simple email pattern: something@something.something
  static final RegExp _emailPattern =
      RegExp(r'^[\w.+-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)*\.[A-Za-z]{2,}$');

  @override
  void dispose() {
    // Controllers must be disposed to free memory.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------- Validators: return an error message, or null if valid ----------

  String? _validateEmail(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter your email';
    }
    if (!_emailPattern.hasMatch(value.trim())) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your password';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  // ---------- Login logic ----------

  Future<void> _handleLogin() async {
    // Hide the keyboard.
    FocusScope.of(context).unfocus();

    // Step 1: check the fields are filled in correctly.
    final bool isFormValid = _formKey.currentState?.validate() ?? false;
    if (!isFormValid) {
      return;
    }

    // Step 2: show a loading spinner while we check the account.
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 500));

    // Step 3: check the demo account or an account made with Sign Up.
    final String? error = await AuthService.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );
    if (!mounted) {
      return;
    }
    setState(() => _isLoading = false);

    if (error == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Welcome back, ${AuthService.currentUser?.name}!'),
        ),
      );
      // Replace Login with the main app so Back does not return to Login.
      Navigator.pushReplacementNamed(context, AppConstants.mainRoute);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.error,
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(error, style: const TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      );
    }
  }

  /// Fills the form with the demo credentials (handy during the demo).
  void _fillDemoCredentials() {
    setState(() {
      _emailController.text = AppConstants.demoEmail;
      _passwordController.text = AppConstants.demoPassword;
    });
  }

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.sizeOf(context).width;

    return Scaffold(
      body: SafeArea(
        // Center + ConstrainedBox keeps the form a nice width on tablets.
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: SportifyLogo(size: screenWidth < 360 ? 72 : 88),
                    ),
                    const SizedBox(height: 20),
                    const Center(child: SportifyWordmark(fontSize: 24)),
                    const SizedBox(height: 36),
                    const Text(
                      'Welcome Back!',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Sign in to watch the latest sports highlights.',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ---------- Email field ----------
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autocorrect: false,
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: _validateEmail,
                    ),
                    const SizedBox(height: 16),

                    // ---------- Password field ----------
                    TextFormField(
                      controller: _passwordController,
                      obscureText: _isPasswordHidden,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) => _handleLogin(),
                      style: const TextStyle(color: AppColors.textPrimary),
                      decoration: InputDecoration(
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        prefixIcon: const Icon(Icons.lock_outline),
                        // IconButton toggles password visibility.
                        suffixIcon: IconButton(
                          tooltip: _isPasswordHidden
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            _isPasswordHidden
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                          onPressed: () {
                            // setState() tells Flutter to rebuild the UI.
                            setState(() {
                              _isPasswordHidden = !_isPasswordHidden;
                            });
                          },
                        ),
                      ),
                      validator: _validatePassword,
                    ),
                    const SizedBox(height: 28),

                    // ---------- Login button ----------
                    SizedBox(
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        child: _isLoading
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: AppColors.background,
                                ),
                              )
                            : const Text('SIGN IN'),
                      ),
                    ),
                    const SizedBox(height: 28),

                    // ---------- Link to the Sign Up screen ----------
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Don't have an account?",
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pushNamed(
                              context, AppConstants.signupRoute),
                          child: const Text(
                            'Sign Up',
                            style: TextStyle(
                              color: AppColors.accent,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ---------- Demo credentials box ----------
                    _DemoCredentialsBox(onUseDemo: _fillDemoCredentials),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small info box showing the demo login. Tapping it fills the form.
class _DemoCredentialsBox extends StatelessWidget {
  final VoidCallback onUseDemo;

  const _DemoCredentialsBox({required this.onUseDemo});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onUseDemo,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.accent.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
        ),
        child: const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.accent, size: 22),
            SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Demo credentials (tap to fill)',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Email: ${AppConstants.demoEmail}\n'
                    'Password: ${AppConstants.demoPassword}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
