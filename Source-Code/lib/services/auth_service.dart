import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../models/auth_user.dart';

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Offline-first local authentication service backed by SharedPreferences.
/// Keeps registered accounts, hashed credentials, and remembered session state
/// entirely on-device without external network dependencies.
class AuthService {
  AuthService(this._prefs);

  final SharedPreferences _prefs;

  static final RegExp _emailPattern = RegExp(
    r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$',
  );

  static String? validateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Please enter your full name.';
    if (trimmed.length < 2) return 'Name must be at least 2 characters.';
    return null;
  }

  static String? validateEmail(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) return 'Please enter your email address.';
    if (!_emailPattern.hasMatch(trimmed)) {
      return 'Please enter a valid email address.';
    }
    return null;
  }

  static String? validatePassword(String value) {
    if (value.isEmpty) return 'Please enter your password.';
    if (value.length < 6) return 'Password must be at least 6 characters.';
    return null;
  }

  String _hashPassword(String email, String password) {
    final normalized = 'kadhora::$email::$password';
    final bytes = utf8.encode(normalized);
    var h1 = 0x811c9dc5;
    var h2 = 0x9e3779b9;
    for (final unit in bytes) {
      h1 = ((h1 ^ unit) * 0x01000193) & 0xFFFFFFFF;
      h2 = ((h2 ^ (unit + 31)) * 0x01000193) & 0xFFFFFFFF;
    }
    return '${h1.toRadixString(16).padLeft(8, '0')}${h2.toRadixString(16).padLeft(8, '0')}';
  }

  Map<String, Map<String, dynamic>> _loadAccounts() {
    final raw = _prefs.getString(AppConstants.keyAuthUsers);
    if (raw == null || raw.isEmpty) return {};
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final result = <String, Map<String, dynamic>>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = value;
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAccounts(Map<String, Map<String, dynamic>> accounts) async {
    await _prefs.setString(AppConstants.keyAuthUsers, jsonEncode(accounts));
  }

  bool loadRememberSession() {
    return _prefs.getBool(AppConstants.keyRememberSession) ?? true;
  }

  /// Restores the remembered user session on fresh app launch, if present.
  AuthUser? loadActiveSession() {
    if (!loadRememberSession()) return null;
    final raw = _prefs.getString(AppConstants.keyActiveUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final user = AuthUser.fromJson(decoded);
      if (user.email.isEmpty) return null;
      return user;
    } catch (_) {
      return null;
    }
  }

  Future<AuthUser> signUp({
    required String name,
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    final nameErr = validateName(name);
    if (nameErr != null) throw AuthException(nameErr);
    final emailErr = validateEmail(email);
    if (emailErr != null) throw AuthException(emailErr);
    final passErr = validatePassword(password);
    if (passErr != null) throw AuthException(passErr);

    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();
    if (accounts.containsKey(normalizedEmail)) {
      throw const AuthException(
        'An account with this email already exists. Please sign in instead.',
      );
    }

    final user = AuthUser(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      name: name.trim(),
      email: normalizedEmail,
      createdAt: DateTime.now(),
    );

    accounts[normalizedEmail] = {
      ...user.toJson(),
      'passwordHash': _hashPassword(normalizedEmail, password),
    };
    await _saveAccounts(accounts);
    await _persistSession(user, rememberSession);
    return user;
  }

  Future<AuthUser> signIn({
    required String email,
    required String password,
    required bool rememberSession,
  }) async {
    final emailErr = validateEmail(email);
    if (emailErr != null) throw AuthException(emailErr);
    if (password.isEmpty) {
      throw const AuthException('Please enter your password.');
    }

    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();
    final record = accounts[normalizedEmail];
    if (record == null) {
      throw const AuthException(
        'No account found for this email. Please create an account first.',
      );
    }

    final salt = record['salt'] as String? ?? normalizedEmail;
    final expectedHash = record['passwordHash'] as String? ?? '';
    final actualHash = _hashPassword(salt, password);
    if (expectedHash != actualHash) {
      throw const AuthException('Incorrect password. Please try again.');
    }

    final user = AuthUser.fromJson(record);
    await _persistSession(user, rememberSession);
    return user;
  }

  Future<void> resetPassword({
    required String email,
    required String newPassword,
  }) async {
    final emailErr = validateEmail(email);
    if (emailErr != null) throw AuthException(emailErr);
    final passErr = validatePassword(newPassword);
    if (passErr != null) throw AuthException(passErr);

    final normalizedEmail = email.trim().toLowerCase();
    final accounts = _loadAccounts();
    final record = accounts[normalizedEmail];
    if (record == null) {
      throw const AuthException(
        'No registered account matches this email address.',
      );
    }

    final salt = record['salt'] as String? ?? normalizedEmail;
    record['salt'] = salt;
    record['passwordHash'] = _hashPassword(salt, newPassword);
    accounts[normalizedEmail] = record;
    await _saveAccounts(accounts);
  }

  Future<void> _persistSession(AuthUser user, bool rememberSession) async {
    await _prefs.setBool(AppConstants.keyRememberSession, rememberSession);
    if (rememberSession) {
      await _prefs.setString(AppConstants.keyActiveUser, jsonEncode(user.toJson()));
    } else {
      await _prefs.remove(AppConstants.keyActiveUser);
    }
  }

  Future<AuthUser> updateProfile({
    required AuthUser currentUser,
    required String newName,
    required String newEmail,
  }) async {
    final nameErr = validateName(newName);
    if (nameErr != null) throw AuthException(nameErr);
    final emailErr = validateEmail(newEmail);
    if (emailErr != null) throw AuthException(emailErr);

    final trimmedName = newName.trim();
    final normalizedEmail = newEmail.trim().toLowerCase();
    final accounts = _loadAccounts();

    if (normalizedEmail != currentUser.email &&
        accounts.containsKey(normalizedEmail)) {
      throw const AuthException(
        'Another account is already registered with that email address.',
      );
    }

    final updated = AuthUser(
      id: currentUser.id,
      name: trimmedName,
      email: normalizedEmail,
      createdAt: currentUser.createdAt,
    );

    final existing = accounts.remove(currentUser.email);
    if (existing != null) {
      existing['salt'] = existing['salt'] as String? ?? currentUser.email;
      existing['name'] = trimmedName;
      existing['email'] = normalizedEmail;
      accounts[normalizedEmail] = existing;
      await _saveAccounts(accounts);
    }

    if (loadRememberSession()) {
      await _prefs.setString(
        AppConstants.keyActiveUser,
        jsonEncode(updated.toJson()),
      );
    }
    return updated;
  }

  Future<AuthUser> updateDisplayName({
    required AuthUser currentUser,
    required String newName,
  }) async {
    final nameErr = validateName(newName);
    if (nameErr != null) throw AuthException(nameErr);

    final trimmed = newName.trim();
    final updated = AuthUser(
      id: currentUser.id,
      name: trimmed,
      email: currentUser.email,
      createdAt: currentUser.createdAt,
    );

    final accounts = _loadAccounts();
    final existing = accounts[currentUser.email];
    if (existing != null) {
      existing['name'] = trimmed;
      accounts[currentUser.email] = existing;
      await _saveAccounts(accounts);
    }

    if (loadRememberSession()) {
      await _prefs.setString(
        AppConstants.keyActiveUser,
        jsonEncode(updated.toJson()),
      );
    }
    return updated;
  }

  Future<void> signOut() async {
    await _prefs.remove(AppConstants.keyActiveUser);
  }
}
