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
  User? get currentUser => _authService.currentUser;
  Stream<User?> get authStateChanges => _authService.authStateChanges;

  // Sign in with email and password
  Future<void> signIn(String email, String password) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signInWithEmail(email, password);
      await loadUserData();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Register new user
  Future<void> register(String email, String password, String displayName) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.registerWithEmail(email, password, displayName);
      await loadUserData();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Load user data from Firestore
  Future<void> loadUserData() async {
    if (_authService.currentUser != null) {
      try {
        _userModel = await _authService.getUserDocument(_authService.currentUser!.uid);
        notifyListeners();
      } catch (e) {
        debugPrint('Error loading user data: $e');
      }
    }
  }

  // Update user profile
  Future<void> updateProfile(String displayName, String? photoUrl) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.updateUserProfile(displayName, photoUrl);
      await loadUserData();
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      rethrow;
    }

    _isLoading = false;
    notifyListeners();
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _userModel = null;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    try {
      await _authService.resetPassword(email);
    } catch (e) {
      rethrow;
    }
  }

  // Check if user is authenticated
  bool get isAuthenticated => _authService.currentUser != null;

  // Get user ID
  String? get userId => _authService.currentUser?.uid;

  // Get user email
  String? get userEmail => _authService.currentUser?.email;

  // Get user display name
  String? get userDisplayName => _authService.currentUser?.displayName;

  // Initialize auth listener
  void initializeAuthListener() {
    _authService.authStateChanges.listen((User? user) {
      if (user != null) {
        loadUserData();
      } else {
        _userModel = null;
        notifyListeners();
      }
    });
  }

  // Refresh current user
  Future<void> refreshUser() async {
    await _authService.currentUser?.reload();
    await loadUserData();
  }
}