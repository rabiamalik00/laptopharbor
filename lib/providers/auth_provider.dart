import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final fb_auth.FirebaseAuth _firebaseAuth = fb_auth.FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  UserModel? _currentUser;
  bool _isLoading = true;
  static const String _superAdminEmail = 'admin@gmail.com';

  bool get isLoggedIn => _currentUser != null;
  bool get isLoading => _isLoading;
  UserModel? get currentUser => _currentUser;
  bool get isAdmin => _currentUser?.isAdmin == true;

  AuthProvider() {
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    _firebaseAuth.authStateChanges().listen((user) async {
      if (user == null) {
        _currentUser = null;
        _isLoading = false;
        notifyListeners();
        return;
      }
      await _loadUserFromFirestore(user.uid);
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> _loadUserFromFirestore(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    final data = doc.data();
    if (data == null) {
      _currentUser = null;
      return;
    }
    final loaded = UserModel.fromMap(data);
    if (loaded.isDisabled) {
      await _firebaseAuth.signOut();
      _currentUser = null;
      return;
    }
    final shouldBeAdmin = loaded.email.toLowerCase() == _superAdminEmail;
    if (shouldBeAdmin && !loaded.isAdmin) {
      final updated = loaded.copyWith(isAdmin: true);
      await _firestore.collection('users').doc(uid).set(
            {'isAdmin': true},
            SetOptions(merge: true),
          );
      _currentUser = updated;
      return;
    }
    _currentUser = loaded;
  }

  String _errorToMessage(Object error) {
    if (error is fb_auth.FirebaseAuthException) {
      switch (error.code) {
        case 'invalid-email':
          return 'Invalid email format.';
        case 'user-not-found':
          return 'No account found for this email.';
        case 'wrong-password':
        case 'invalid-credential':
          return 'Incorrect email or password.';
        case 'email-already-in-use':
          return 'An account already exists with this email.';
        case 'weak-password':
          return 'Password must be at least 6 characters.';
        case 'too-many-requests':
          return 'Too many attempts. Please try again later.';
        default:
          return error.message ?? 'Authentication failed.';
      }
    }
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Permission denied. Please check Firestore rules.';
        case 'unavailable':
          return 'Firebase service is currently unavailable.';
        default:
          return error.message ?? 'A Firebase error occurred.';
      }
    }
    return 'Unexpected error occurred. Please try again.';
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    if (email.trim().isEmpty || password.trim().isEmpty) {
      return 'Email and password are required.';
    }
    try {
      _isLoading = true;
      notifyListeners();
      final credential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final uid = credential.user!.uid;

      final userDocRef = _firestore.collection('users').doc(uid);
      final existing = await userDocRef.get();
      if (!existing.exists) {
        final now = DateTime.now();
        final normalizedEmail = credential.user?.email?.trim().toLowerCase() ?? email.trim().toLowerCase();
        final newUser = UserModel(
          uid: uid,
          fullName: credential.user?.displayName?.trim().isNotEmpty == true
              ? credential.user!.displayName!.trim()
              : 'User',
          email: normalizedEmail,
          phone: '',
          profileImageUrl:
              'https://ui-avatars.com/api/?background=0A2540&color=fff&name=${Uri.encodeComponent(normalizedEmail)}',
          isAdmin: normalizedEmail == _superAdminEmail,
          isDisabled: false,
          createdAt: now,
          lastLoginAt: now,
        );
        await userDocRef.set(newUser.toMap(), SetOptions(merge: true));
      } else {
        await userDocRef.set({
          'lastLoginAt': DateTime.now().toIso8601String(),
        }, SetOptions(merge: true));
      }

      await _loadUserFromFirestore(uid);
      if (_currentUser == null) {
        _isLoading = false;
        notifyListeners();
        return 'Your account has been disabled by admin.';
      }
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (error) {
      _isLoading = false;
      notifyListeners();
      return _errorToMessage(error);
    }
  }

  Future<String?> signup({
    required String fullName,
    required String email,
    required String password,
    required String phone,
  }) async {
    if (fullName.trim().isEmpty ||
        email.trim().isEmpty ||
        password.trim().length < 6 ||
        phone.trim().isEmpty) {
      return 'Please fill all fields correctly.';
    }
    try {
      _isLoading = true;
      notifyListeners();
      final credential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );
      final now = DateTime.now();
      final usersCount = (await _firestore.collection('users').limit(1).get()).size;
      final normalizedEmail = email.trim().toLowerCase();
      final shouldBeAdmin =
          usersCount == 0 || normalizedEmail == _superAdminEmail;
      final user = UserModel(
        uid: credential.user!.uid,
        fullName: fullName.trim(),
        email: normalizedEmail,
        phone: phone.trim(),
        profileImageUrl:
            'https://ui-avatars.com/api/?background=0A2540&color=fff&name=${Uri.encodeComponent(fullName.trim())}',
        isAdmin: shouldBeAdmin,
        isDisabled: false,
        createdAt: now,
        lastLoginAt: now,
      );
      await _firestore.collection('users').doc(user.uid).set(user.toMap());
      _currentUser = user;
      _isLoading = false;
      notifyListeners();
      return null;
    } catch (error) {
      _isLoading = false;
      notifyListeners();
      return _errorToMessage(error);
    }
  }

  Future<String?> sendPasswordResetEmail(String email) async {
    if (email.trim().isEmpty) {
      return 'Email is required.';
    }
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email.trim());
      return null;
    } catch (error) {
      return _errorToMessage(error);
    }
  }

  Future<String?> updateProfile({
    required String fullName,
    required String phone,
    required String profileImageUrl,
  }) async {
    if (_currentUser == null) {
      return 'No logged in user found.';
    }
    try {
      final updated = _currentUser!.copyWith(
        fullName: fullName.trim(),
        phone: phone.trim(),
        profileImageUrl: profileImageUrl.trim(),
      );
      await _firestore.collection('users').doc(updated.uid).set(
            updated.toMap(),
            SetOptions(merge: true),
          );
      _currentUser = updated;
      notifyListeners();
      return null;
    } catch (_) {
      return 'Failed to update profile.';
    }
  }

  Future<void> refreshUser() async {
    final user = _currentUser;
    if (user == null) return;
    await _loadUserFromFirestore(user.uid);
    notifyListeners();
  }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
    _currentUser = null;
    notifyListeners();
  }
}
