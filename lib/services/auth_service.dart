import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

/// Handles sign up / sign in / sign out and exposes the current app user
/// (including their role) to the rest of the app.
class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  User? _firebaseUser;
  AppUser? _appUser;
  bool _loading = true;

  AuthService() {
    _auth.authStateChanges().listen(_onAuthStateChanged);
  }

  User? get firebaseUser => _firebaseUser;
  AppUser? get appUser => _appUser;
  bool get isLoading => _loading;
  bool get isLoggedIn => _firebaseUser != null;
  bool get isAdmin => _appUser?.isAdmin ?? false;

  Future<void> _onAuthStateChanged(User? user) async {
    _firebaseUser = user;
    if (user == null) {
      _appUser = null;
      _loading = false;
      notifyListeners();
      return;
    }
    await _loadAppUser(user.uid);
  }

  Future<void> _loadAppUser(String uid) async {
    final doc = await _db.collection(AppConstants.usersCollection).doc(uid).get();
    if (doc.exists) {
      _appUser = AppUser.fromSnapshot(doc);
    }
    _loading = false;
    notifyListeners();
  }

  /// Registers a new CUSTOMER account. Staff/admin accounts should be
  /// created by the parlor owner (see README) and have their role set
  /// to 'admin' directly in Firestore.
  Future<String?> signUpCustomer({
    required String name,
    required String phone,
    required String email,
    required String password,
  }) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final newUser = AppUser(
        uid: cred.user!.uid,
        name: name.trim(),
        phone: phone.trim(),
        email: email.trim(),
        role: AppConstants.roleCustomer,
      );
      await _db
          .collection(AppConstants.usersCollection)
          .doc(newUser.uid)
          .set(newUser.toMap());
      _appUser = newUser;
      notifyListeners();
      return null; // success
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign up failed';
    }
  }

  /// Signs in an existing user. [expectedRole] optionally enforces that the
  /// logged-in account matches the role of the login screen used
  /// (e.g. prevents a customer from using the staff login screen).
  Future<String?> signIn({
    required String email,
    required String password,
    String? expectedRole,
  }) async {
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final doc = await _db
          .collection(AppConstants.usersCollection)
          .doc(cred.user!.uid)
          .get();

      if (!doc.exists) {
        await _auth.signOut();
        return 'No profile found for this account.';
      }
      final user = AppUser.fromSnapshot(doc);

      if (expectedRole != null && user.role != expectedRole) {
        await _auth.signOut();
        return expectedRole == AppConstants.roleAdmin
            ? 'This account is not registered as staff.'
            : 'Please use the staff login for this account.';
      }

      _appUser = user;
      notifyListeners();
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Sign in failed';
    }
  }

  Future<void> signOut() async {
    await _auth.signOut();
    _appUser = null;
    notifyListeners();
  }

  Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      return null;
    } on FirebaseAuthException catch (e) {
      return e.message ?? 'Could not send reset email';
    }
  }
}