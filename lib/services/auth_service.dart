import 'dart:convert';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:http/http.dart' as http;

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  // Update this to match your Flask server's IP and port!
  // Note: Your Flask script uses port 5000.
  // For the Android Emulator, use the special IP 10.0.2.2 to connect to your PC.
  final String _flaskApiUrl = 'http://10.0.2.2:5000/api';

  // GET CURRENT USER
  User? get currentUser => _auth.currentUser;

  // 1. SIGN UP
  Future<UserCredential?> signUp(
      String email, String password, String barangay) async {
    try {
      // Step A: Create user in Firebase securely
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential;
    } on FirebaseAuthException catch (e) {
      print("Firebase Sign Up Error: ${e.message}");
      return null;
    }
  }

  // 2. LOGIN
  Future<UserCredential?> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      print("Firebase Login Error: ${e.message}");
      return null;
    }
  }

  // 3. LOGOUT
  Future<void> logout() async {
    await _auth.signOut();
  }
}
