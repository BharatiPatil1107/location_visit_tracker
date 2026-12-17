// ignore_for_file: avoid_print

import 'package:location_visit_tracker/models/user_model.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  // Static user credentials for demo
  static const List<Map<String, String>> _staticUsers = [
    {
      'email': 'john@company.com',
      'password': 'password123',
      'name': 'John Doe',
      'phone': '+1234567890',
      'designation': 'Field Sales Executive',
      'department': 'Sales',
    },
    {
      'email': 'jane@company.com',
      'password': 'password123',
      'name': 'Jane Smith',
      'phone': '+0987654321',
      'designation': 'Territory Manager',
      'department': 'Sales',
    },
    {
      'email': 'admin@company.com',
      'password': 'admin123',
      'name': 'Admin User',
      'phone': '+1111111111',
      'designation': 'Administrator',
      'department': 'Admin',
    },
  ];

  // Validate login credentials
  UserModel? login(String email, String password) {
    try {
      final user = _staticUsers.firstWhere(
        (user) => user['email'] == email && user['password'] == password,
        orElse: () => {},
      );

      if (user.isEmpty) {
        return null;
      }

      // Create UserModel from static data
      return UserModel(
        id: email.split('@').first,
        name: user['name'] ?? '',
        email: email,
        phone: user['phone'] ?? '',
        designation: user['designation'] ?? '',
        department: user['department'] ?? '',
        createdAt: DateTime.now(),
      );
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  // Validate email format
  bool isValidEmail(String email) {
    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    return emailRegex.hasMatch(email);
  }

  // Check if email exists in static users
  bool emailExists(String email) {
    return _staticUsers.any((user) => user['email'] == email);
  }

  // Get all available demo accounts
  List<Map<String, String>> getDemoAccounts() {
    return _staticUsers;
  }
}
