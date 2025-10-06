import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _fireStore = FirebaseFirestore.instance;

  User? getCurrentUser() {
    return _auth.currentUser;
  }

  // LOGIN
  void loginService(BuildContext context, String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      Navigator.pop(context);
      Navigator.pushReplacementNamed(context, '/mainMenu');
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context);

      // ✅ Show different snackbars depending on error code
      String message;
      switch (e.code) {
        case "user-not-found":
          message = "No user found for that email.";
          break;
        case "wrong-password":
          message = "Incorrect password.";
          break;
        case "invalid-email":
          message = "Invalid email format.";
          break;
        case "user-disabled":
          message = "This account has been disabled.";
          break;
        default:
          message = "Login failed. Please try again.";
      }

      _showSnack(context, message);
    } catch (e) {
      Navigator.pop(context);
      _showSnack(context, "Something went wrong. Please try again.");
    }
  }

  // REGISTER
  void registerService(
      BuildContext context, String email, String password, String confirmPassword) async {
    try {
      if (password == confirmPassword) {
        await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        Navigator.pop(context);
        Navigator.pop(context);

        _showSnack(context, "Registration successful!");
      } else {
        Navigator.pop(context);
        _showSnack(context, "Passwords do not match.");
      }
    } on FirebaseAuthException catch (e) {
      Navigator.pop(context);

      String message;
      switch (e.code) {
        case "email-already-in-use":
          message = "This email is already registered.";
          break;
        case "weak-password":
          message = "Password should be at least 6 characters.";
          break;
        case "invalid-email":
          message = "Invalid email format.";
          break;
        default:
          message = "Registration failed. Please try again.";
      }

      _showSnack(context, message);
    } catch (e) {
      Navigator.pop(context);
      _showSnack(context, "Something went wrong. Please try again.");
    }
  }

  // LOGOUT
  void logout() {
    FirebaseAuth.instance.signOut();
  }

  // SHOW SNACK BAR
  void _showSnack(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
