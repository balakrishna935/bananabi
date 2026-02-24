import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../analytics.dart';
import '../authentication/auth_service.dart';
import '../authentication/user_model.dart';

class UserProvider with ChangeNotifier {
  User? _user;
  String? _token;

  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _token != null;

  Future<void> loadSavedUser() async {
    final prefs = await SharedPreferences.getInstance();
    final String? userJson = prefs.getString('user_data');
    final String? savedToken = prefs.getString('session_token');

    if (userJson != null && savedToken != null) {
      _user = User.fromJson(jsonDecode(userJson));
      _token = savedToken;
      notifyListeners();
    }
  }

  Future<void> setUserData(AuthResponse response) async {
    _user = response.user;
    _token = response.token;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('bg_user_id', response.user.id);
    await prefs.setString('user_data', jsonEncode(response.user.toJson()));
    await prefs.setString('session_token', response.token);

    notifyListeners();
  }

  Future<void> logout() async {
    // Clear in-memory state
    _user = null;
    _token = null;

    // Clear API in-memory token
    OtpApiService.logout();

    // Clear analytics identity (if you are identifying users)
    await AnalyticsService.clearUser();

    // Clear all SharedPreferences keys related to session
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    notifyListeners();
  }
}
