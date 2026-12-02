import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static final AuthService instance = AuthService._();
  AuthService._();

  static const String _accountsKey = 'accounts';
  static const String _activeUserKey = 'active_user';

  String? currentUser;

  Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    currentUser = prefs.getString(_activeUserKey);
  }

  Future<void> signup(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();

    final accountsJson = prefs.getString(_accountsKey);

    final List<dynamic> accounts = accountsJson == null
        ? []
        : jsonDecode(accountsJson);

    final normalizedEmail = email.trim().toLowerCase();

    final exists = accounts.any(
      (account) =>
          account['email'].toString().trim().toLowerCase() ==
          normalizedEmail,
    );

    if (exists) {
      throw Exception('This account already exists.');
    }

    accounts.add({
      'email': normalizedEmail,
      'password': password,
    });

    await prefs.setString(_accountsKey, jsonEncode(accounts));

    debugPrint('SIGNUP: Account saved successfully.');

    await _setActiveUser(normalizedEmail, prefs);
  }

  Future<void> login(String email, String password) async {
    final prefs = await SharedPreferences.getInstance();

    final accountsJson = prefs.getString(_accountsKey);

    final List<dynamic> accounts = accountsJson == null
        ? []
        : jsonDecode(accountsJson);

    final normalizedEmail = email.trim().toLowerCase();

    debugPrint('LOGIN: Saved accounts count = ${accounts.length}');
    debugPrint('LOGIN: Email entered = $normalizedEmail');

    final account = accounts.where(
      (account) =>
          account['email'].toString().trim().toLowerCase() ==
              normalizedEmail &&
          account['password'] == password,
    );

    if (account.isEmpty) {
      debugPrint('LOGIN: Account not found or password does not match.');
      throw Exception('Invalid email or password.');
    }

    debugPrint('LOGIN: Successful.');

    await _setActiveUser(normalizedEmail, prefs);
  }

  Future<void> _setActiveUser(
    String email,
    SharedPreferences prefs,
  ) async {
    await prefs.setString(_activeUserKey, email);
    currentUser = email;
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_activeUserKey);

    currentUser = null;
  }

  Future<List<String>> getFavorites() async {
    if (currentUser == null) return [];

    final prefs = await SharedPreferences.getInstance();

    return prefs.getStringList('favorites_$currentUser') ?? [];
  }

  Future<void> addFavorite(String animeId) async {
    if (currentUser == null) return;

    final favorites = await getFavorites();

    if (!favorites.contains(animeId)) {
      favorites.add(animeId);
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList('favorites_$currentUser', favorites);
  }

  Future<void> removeFavorite(String animeId) async {
    if (currentUser == null) return;

    final favorites = await getFavorites();

    favorites.remove(animeId);

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList('favorites_$currentUser', favorites);
  }
}