// lib/services/user_session.dart
import 'package:iTech/models/user.dart';

class UserSession {
  static final UserSession _instance = UserSession._internal();
  factory UserSession() => _instance;
  UserSession._internal();

  User? _currentUser;

  // Getter untuk akses user dari mana saja
  User? get currentUser => _currentUser;

  // Cek apakah user sudah login
  bool get isLoggedIn => _currentUser != null;

  // Login - set user data
  void login(User user) {
    _currentUser = user;
    print('User logged in: ${user.name}');
  }

  // Logout - clear user data
  void logout() {
    _currentUser = null;
    print('User logged out');
  }

  // Update user data
  void updateUser(User user) {
    _currentUser = user;
    print('User data updated: ${user.name}');
  }

  // Get user info cepat
  String get userInfo {
    if (_currentUser == null) return 'No user';
    return '${_currentUser!.name} (${_currentUser!.email})';
  }
}