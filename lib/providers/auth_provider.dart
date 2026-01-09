import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../models/user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  UserModel? _userModel;
  bool _isLoading = false;

  UserModel? get userModel => _userModel;
  bool get isLoading => _isLoading;

  AuthProvider() {
    _authService.user.listen((user) async {
      if (user != null) {
        _userModel = await _authService.getUserData(user.uid);
      } else {
        _userModel = null;
      }
      notifyListeners();
    });
  }

  Future<void> login(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      UserCredential? creds = await _authService.login(email, password);
      if (creds?.user != null) {
        _userModel = await _authService.getUserData(creds!.user!.uid);
      }
    } catch (e) {
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> demoLogin(UserRole role) async {
    _isLoading = true;
    notifyListeners();
    
    await Future.delayed(const Duration(seconds: 1)); // Simulate network
    
    _userModel = UserModel(
      uid: 'mock_uid',
      name: role == UserRole.student ? 'John Doe' : (role == UserRole.faculty ? 'Prof. Smith' : 'Admin User'),
      email: 'demo@unitrack.com',
      role: role,
      studentId: role == UserRole.student ? 'STU12345' : null,
    );
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> logout() async {
    try {
      await _authService.signOut();
    } catch (_) {}
    _userModel = null;
    notifyListeners();
  }
}
