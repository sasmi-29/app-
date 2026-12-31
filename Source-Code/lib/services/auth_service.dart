import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_constants.dart';
import '../core/auth_exception.dart';
import '../models/user_account.dart';
import '../utils/password_hasher.dart';

class AuthService {
  const AuthService();

  Future<List<UserAccount>> _loadUsers(SharedPreferences prefs) async {
    final raw = prefs.getString(AppConstants.usersStorageKey);
    if (raw == null || raw.isEmpty) return [];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded
        .map((item) => UserAccount.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveUsers(
    SharedPreferences prefs,
    List<UserAccount> users,
  ) async {
    final encoded = jsonEncode(users.map((u) => u.toJson()).toList());
    await prefs.setString(AppConstants.usersStorageKey, encoded);
  }

  Future<UserAccount?> restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final sessionId = prefs.getString(AppConstants.sessionUserIdKey);
    if (sessionId == null || sessionId.isEmpty) return null;
    final users = await _loadUsers(prefs);
    for (final user in users) {
      if (user.id == sessionId) return user;
    }
    return null;
  }

  Future<UserAccount> signUp({
    required String fullName,
    required String email,
    required String neighbourhood,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers(prefs);

    final alreadyExists =
        users.any((u) => u.email.toLowerCase() == normalizedEmail);
    if (alreadyExists) {
      throw const AuthException(
        'An account with this email already exists. Try signing in instead.',
        field: 'email',
      );
    }

    final salt = PasswordHasher.generateSalt();
    final hash = PasswordHasher.hash(password, salt);
    final user = UserAccount(
      id: 'usr_${DateTime.now().microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      neighbourhood: neighbourhood.trim(),
      createdAt: DateTime.now(),
      passwordHash: hash,
      salt: salt,
    );

    users.add(user);
    await _saveUsers(prefs, users);
    await prefs.setString(AppConstants.sessionUserIdKey, user.id);
    return user;
  }

  Future<UserAccount> signIn({
    required String email,
    required String password,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedEmail = email.trim().toLowerCase();
    final users = await _loadUsers(prefs);

    UserAccount? match;
    for (final user in users) {
      if (user.email.toLowerCase() == normalizedEmail) {
        match = user;
        break;
      }
    }

    if (match == null) {
      throw const AuthException(
        'No Tevora account found for that email address. Please sign up first.',
        field: 'email',
      );
    }

    final valid = PasswordHasher.verify(
      password,
      match.salt,
      match.passwordHash,
    );
    if (!valid) {
      throw const AuthException(
        'Incorrect password. Please double-check and try again.',
        field: 'password',
      );
    }

    await prefs.setString(AppConstants.sessionUserIdKey, match.id);
    return match;
  }

  Future<UserAccount> updateProfile({
    required String userId,
    required String fullName,
    required String neighbourhood,
    required String bio,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final users = await _loadUsers(prefs);
    final idx = users.indexWhere((u) => u.id == userId);
    if (idx == -1) {
      throw const AuthException('Could not find your account to update.');
    }

    final updated = users[idx].copyWith(
      fullName: fullName.trim(),
      neighbourhood: neighbourhood.trim(),
      bio: bio.trim(),
    );
    users[idx] = updated;
    await _saveUsers(prefs, users);
    return updated;
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.sessionUserIdKey);
  }
}
