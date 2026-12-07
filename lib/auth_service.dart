import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'player_home.dart';
import 'owner_home.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  // Create account + save the user document in users/{uid}
  Future<String> signUp({
    required String name,
    required String email,
    required String password,
    required DateTime birthdate,
    required String role,
  }) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await _db.collection('users').doc(cred.user!.uid).set({
      'name': name,
      'email': email,
      'role': role,
      'birthdate': Timestamp.fromDate(birthdate),
      'createdAt': FieldValue.serverTimestamp(),
    });
    return role;
  }

  // Log in and return the role saved in Firestore
  Future<String> login(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    final doc = await _db.collection('users').doc(cred.user!.uid).get();
    return (doc.data()?['role'] as String?) ?? 'player';
  }
}

// Turn Firebase error codes into friendly messages
String authErrorMessage(FirebaseAuthException e) {
  switch (e.code) {
    case 'email-already-in-use':
      return 'This email is already registered. Try logging in.';
    case 'wrong-password':
    case 'invalid-credential':
      return 'Wrong email or password.';
    case 'user-not-found':
      return 'No account found with this email.';
    case 'invalid-email':
      return 'The email format is not valid.';
    case 'weak-password':
      return 'Password is too weak (at least 6 characters).';
    case 'network-request-failed':
      return 'No internet connection.';
    case 'too-many-requests':
      return 'Too many attempts. Try again later.';
    default:
      return 'Something went wrong. Please try again.';
  }
}

// Send the user to the right home screen based on role
void goToHome(BuildContext context, String role) {
  final page = role == 'owner' ? const OwnerHome() : const PlayerHome();
  Navigator.pushAndRemoveUntil(
    context,
    MaterialPageRoute(builder: (_) => page),
    (route) => false,
  );
}
