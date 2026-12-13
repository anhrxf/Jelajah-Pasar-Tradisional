import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  static const _accountsKey = 'auth_accounts';
  static const _sessionUserIdKey = 'auth_session_user_id';
  static const _validRoles = {'user', 'admin'};

  bool isSignedIn = false;
  String userId = '';
  String email = '';
  String username = '';
  String fullName = '';
  String role = 'user';
  String? photoBase64;
  String? errorMessage;

  Future<void> loadSession() async {
    final preferences = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(preferences);
    _ensureDemoAccounts(accounts);
    await preferences.setString(_accountsKey, jsonEncode(accounts));

    final savedUserId = preferences.getString(_sessionUserIdKey);
    if (savedUserId != null) {
      final matchingAccounts = accounts.where(
        (account) => account['userId'] == savedUserId,
      );
      if (matchingAccounts.isNotEmpty) {
        _setSignedInAccount(preferences, matchingAccounts.first);
      } else {
        await preferences.remove(_sessionUserIdKey);
      }
    }
    notifyListeners();
  }

  Future<bool> registerAccount({
    required String fullName,
    required String username,
    required String email,
    required String password,
  }) async {
    errorMessage = null;
    final normalizedFullName = fullName.trim();
    final normalizedUsername = username.trim();
    final normalizedEmail = email.trim().toLowerCase();
    if (normalizedFullName.isEmpty ||
        normalizedUsername.isEmpty ||
        normalizedEmail.isEmpty ||
        password.isEmpty) {
      errorMessage = 'Data akun tidak valid atau belum lengkap.';
      notifyListeners();
      return false;
    }

    final preferences = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(preferences);
    final duplicate = accounts.any(
      (account) =>
          (account['email'] as String).toLowerCase() == normalizedEmail ||
          (account['username'] as String).toLowerCase() ==
              normalizedUsername.toLowerCase(),
    );
    if (duplicate) {
      errorMessage = 'Email atau username sudah digunakan.';
      notifyListeners();
      return false;
    }

    accounts.add({
      'userId': 'user_${DateTime.now().microsecondsSinceEpoch}',
      'email': normalizedEmail,
      'username': normalizedUsername,
      'password': password,
      'fullName': normalizedFullName,
      'role': 'user',
    });
    await preferences.setString(_accountsKey, jsonEncode(accounts));
    notifyListeners();
    return true;
  }

  Future<bool> signIn(String email, String password) async {
    errorMessage = null;
    final normalizedEmail = email.trim().toLowerCase();
    final preferences = await SharedPreferences.getInstance();
    final accounts = await _loadAccounts(preferences);
    _ensureDemoAccounts(accounts);
    await preferences.setString(_accountsKey, jsonEncode(accounts));

    Map<String, dynamic>? account;
    for (final candidate in accounts) {
      if ((candidate['email'] as String).toLowerCase() == normalizedEmail &&
          candidate['password'] == password) {
        account = candidate;
        break;
      }
    }
    if (account == null) {
      errorMessage = 'Email atau kata sandi tidak sesuai.';
      notifyListeners();
      return false;
    }

    await preferences.setString(_sessionUserIdKey, account['userId'] as String);
    _setSignedInAccount(preferences, account);
    notifyListeners();
    return true;
  }

  Future<void> updateProfilePhoto(String base64Image) async {
    if (!isSignedIn) {
      throw StateError('Pengguna harus masuk untuk memperbarui foto profil.');
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString('profile_image_data_$userId', base64Image);
    photoBase64 = base64Image;
    notifyListeners();
  }

  Future<void> signOut() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_sessionUserIdKey);
    isSignedIn = false;
    userId = '';
    email = '';
    username = '';
    fullName = '';
    role = 'user';
    photoBase64 = null;
    errorMessage = null;
    notifyListeners();
  }

  Future<List<Map<String, dynamic>>> _loadAccounts(
    SharedPreferences preferences,
  ) async {
    final encodedAccounts = preferences.getString(_accountsKey);
    if (encodedAccounts == null) {
      return [];
    }
    final decoded = jsonDecode(encodedAccounts) as List<dynamic>;
    return decoded
        .map((account) => Map<String, dynamic>.from(account as Map))
        .toList();
  }

  void _ensureDemoAccounts(List<Map<String, dynamic>> accounts) {
    accounts.removeWhere(
      (account) => account['userId'] == 'demo_pedagang1',
    );
    for (final account in accounts) {
      if (!_validRoles.contains(account['role'])) {
        account['role'] = 'user';
      }
    }
    const demoAccounts = [
      {
        'userId': 'demo_admin',
        'email': 'admin@pasar.id',
        'username': 'admin',
        'password': 'Admin123!',
        'fullName': 'Admin Pengelola Pasar',
        'role': 'admin',
      },
      {
        'userId': 'demo_user1',
        'email': 'user1@pasar.id',
        'username': 'pengunjung1',
        'password': 'User123!',
        'fullName': 'Budi Santoso',
        'role': 'user',
      },
    ];
    for (final demoAccount in demoAccounts) {
      if (!accounts.any(
        (account) => account['userId'] == demoAccount['userId'],
      )) {
        accounts.add(Map<String, dynamic>.from(demoAccount));
      }
    }
  }

  void _setSignedInAccount(
    SharedPreferences preferences,
    Map<String, dynamic> account,
  ) {
    isSignedIn = true;
    userId = account['userId'] as String;
    email = account['email'] as String;
    username = account['username'] as String;
    fullName = account['fullName'] as String;
    role = account['role'] as String;
    photoBase64 = preferences.getString('profile_image_data_$userId');
    errorMessage = null;
  }
}
