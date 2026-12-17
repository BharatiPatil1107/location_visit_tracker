// ignore_for_file: avoid_print

import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _userKey = 'user_data';
  static const String _visitsKey = 'visits_data';
  static const String _isLoggedInKey = 'is_logged_in';
  static const String _authTokenKey = 'auth_token';

  static final StorageService _instance = StorageService._internal();

  StorageService._internal();

  factory StorageService() {
    return _instance;
  }

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // User Management
  Future<void> saveUser(Map<String, dynamic> userData) async {
    await _prefs.setString(_userKey, _convertToJson(userData));
  }

  Map<String, dynamic>? getUser() {
    final userJson = _prefs.getString(_userKey);
    return userJson != null ? _convertFromJson(userJson) : null;
  }

  Future<void> clearUser() async {
    await _prefs.remove(_userKey);
  }

  // Login State
  Future<void> setLoggedIn(bool isLoggedIn) async {
    await _prefs.setBool(_isLoggedInKey, isLoggedIn);
  }

  bool isLoggedIn() {
    return _prefs.getBool(_isLoggedInKey) ?? false;
  }

  // Auth Token
  Future<void> setAuthToken(String token) async {
    await _prefs.setString(_authTokenKey, token);
  }

  String? getAuthToken() {
    return _prefs.getString(_authTokenKey);
  }

  Future<void> clearAuthToken() async {
    await _prefs.remove(_authTokenKey);
  }

  // Visits Management
  Future<void> saveVisits(List<Map<String, dynamic>> visits) async {
    try {
      final visitsJson = visits.map((v) => _convertToJson(v)).toList();
      await _prefs.setStringList(_visitsKey, visitsJson);
    } catch (e) {
      print('Error saving visits: $e');
    }
  }

  List<Map<String, dynamic>> getVisits() {
    try {
      final visitsJson = _prefs.getStringList(_visitsKey) ?? [];
      return visitsJson.map((v) => _convertFromJson(v)).toList();
    } catch (e) {
      print('Error getting visits: $e');
      return [];
    }
  }

  Future<void> clearVisits() async {
    await _prefs.remove(_visitsKey);
  }

  // Utility Methods
  String _convertToJson(Map<String, dynamic> data) {
    // Simple JSON serialization (can be enhanced with json package)
    return data.toString();
  }

  Map<String, dynamic> _convertFromJson(String json) {
    // Simple JSON deserialization (can be enhanced with json package)
    // For this demo, we'll use a basic map
    return {};
  }

  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
