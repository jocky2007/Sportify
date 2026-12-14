import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_colors.dart';
import '../constants/app_constants.dart';
import '../models/user_model.dart';

/// Sign up, sign in, session and logout.
///
/// DEMO ONLY: accounts are stored on THIS phone with shared_preferences
/// (passwords are salted + hashed with SHA-256). There is no server, so an
/// account made on one phone does not exist on another. A real app would
/// verify users on a secure backend.
class AuthService {
  AuthService._();

  static const String _usersKey = 'sportify_users';
  static const String _sessionKey = 'sportify_session_email';

  /// The user who is signed in right now (null when signed out).
  static UserModel? currentUser;

  // ---------- helpers ----------

  static String _hash(String email, String password) {
    // The email acts as a "salt" so equal passwords give different hashes.
    return sha256.convert(utf8.encode('$email:$password:sportify')).toString();
  }

  static Future<Map<String, dynamic>> _loadUsers() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_usersKey);
    if (raw == null) return {};
    try {
      final dynamic data = jsonDecode(raw);
      return data is Map<String, dynamic> ? data : {};
    } catch (_) {
      return {};
    }
  }

  static bool _isDemo(String email, String password) =>
      email == AppConstants.demoEmail && password == AppConstants.demoPassword;

  // ---------- public API ----------

  /// Creates an account. Returns an error message, or null on success.
  /// The new user is signed in automatically.
  static Future<String?> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final String cleanEmail = email.trim().toLowerCase();
    if (cleanEmail == AppConstants.demoEmail) {
      return 'This email is reserved for the demo account.';
    }
    final Map<String, dynamic> users = await _loadUsers();
    if (users.containsKey(cleanEmail)) {
      return 'An account with this email already exists. Please sign in.';
    }
    users[cleanEmail] = {
      'name': name.trim(),
      'hash': _hash(cleanEmail, password),
    };
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString(_usersKey, jsonEncode(users));
    await prefs.setString(_sessionKey, cleanEmail);
    currentUser = UserModel(name: name.trim(), email: cleanEmail);
    return null;
  }

  /// Signs in. Returns an error message, or null on success.
  static Future<String?> signIn({
    required String email,
    required String password,
  }) async {
    final String cleanEmail = email.trim().toLowerCase();
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    // 1) The hardcoded demo account.
    if (_isDemo(cleanEmail, password)) {
      await prefs.setString(_sessionKey, cleanEmail);
      currentUser = const UserModel(
        name: AppConstants.demoUsername,
        email: AppConstants.demoEmail,
        isDemo: true,
      );
      return null;
    }

    // 2) Accounts created with Sign Up.
    final Map<String, dynamic> users = await _loadUsers();
    final dynamic record = users[cleanEmail];
    if (record is Map<String, dynamic> &&
        record['hash'] == _hash(cleanEmail, password)) {
      await prefs.setString(_sessionKey, cleanEmail);
      currentUser = UserModel(
        name: (record['name'] ?? 'Player').toString(),
        email: cleanEmail,
      );
      return null;
    }
    return 'Invalid email or password. Please try again.';
  }

  /// Called by the splash screen: restores the saved session, if any.
  /// Returns true when a user is already signed in.
  static Future<bool> restoreSession() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? email = prefs.getString(_sessionKey);
      if (email == null) return false;
      if (email == AppConstants.demoEmail) {
        currentUser = const UserModel(
          name: AppConstants.demoUsername,
          email: AppConstants.demoEmail,
          isDemo: true,
        );
        return true;
      }
      final Map<String, dynamic> users = await _loadUsers();
      final dynamic record = users[email];
      if (record is Map<String, dynamic>) {
        currentUser =
            UserModel(name: (record['name'] ?? 'Player').toString(), email: email);
        return true;
      }
    } catch (_) {
      // Storage problem: just show the login screen.
    }
    return false;
  }

  static Future<void> signOut() async {
    currentUser = null;
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.remove(_sessionKey);
    } catch (_) {}
  }

  /// Asks the user to confirm, then signs out and returns to Login.
  /// pushNamedAndRemoveUntil(..., (route) => false) clears the whole stack.
  static Future<void> confirmLogout(BuildContext context) async {
    final NavigatorState navigator = Navigator.of(context);
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);

    final bool? shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AppColors.card,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Log out?'),
        content: const Text(
          'You will need to sign in again to watch highlights.',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel',
                style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (shouldLogout == true) {
      await signOut();
      navigator.pushNamedAndRemoveUntil(
        AppConstants.loginRoute,
        (route) => false,
      );
      messenger.showSnackBar(
        const SnackBar(content: Text('You have been logged out.')),
      );
    }
  }
}
