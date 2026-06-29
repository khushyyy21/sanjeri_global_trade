import 'package:flutter/foundation.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  static bool isFirebaseInitialized = false;

  // Initialize Firebase Core, catch configuration exceptions gracefully
  static Future<void> initialize() async {
    try {
      // For web or configured mobile setups, we try standard initialization.
      // If configurations are missing, this throws an error, which we catch.
      await Firebase.initializeApp();
      isFirebaseInitialized = true;
      debugPrint("Firebase successfully initialized.");
    } catch (e) {
      isFirebaseInitialized = false;
      debugPrint("Firebase warning: Initialization bypassed. Fallback to SQL XAMPP backend active.");
      debugPrint("Error detail: $e");
    }
  }

  // Firebase Auth: Signup (optional service)
  static Future<UserCredential?> signupWithFirebase(String email, String password) async {
    if (!isFirebaseInitialized) return null;
    try {
      final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } catch (e) {
      debugPrint("Firebase signup error: $e");
      rethrow;
    }
  }

  // Firebase Auth: Login (optional service)
  static Future<UserCredential?> loginWithFirebase(String email, String password) async {
    if (!isFirebaseInitialized) return null;
    try {
      final credential = await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return credential;
    } catch (e) {
      debugPrint("Firebase login error: $e");
      rethrow;
    }
  }

  // Firebase Auth: Sign Out
  static Future<void> signOut() async {
    if (isFirebaseInitialized) {
      await FirebaseAuth.instance.signOut();
    }
  }
}
