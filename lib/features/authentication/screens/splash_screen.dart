import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:test_app/features/home/home_screen.dart';
import 'register_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateAfterSplash();
  }

  Future<void> _navigateAfterSplash() async {
    final results = await Future.wait<dynamic>([
      Future<void>.delayed(const Duration(seconds: 3)),
      _isRegisteredUser(),
    ]);

    if (!mounted) return;

    final bool isRegistered = results[1] as bool;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) =>
            isRegistered ? const HomeScreen() : const RegisterScreen(),
      ),
    );
  }

  Future<bool> _isRegisteredUser() async {
    final User? currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser == null) return false;

    try {
      // Refresh auth state from Firebase server so deleted/disabled users are caught.
      await currentUser.reload();
      final User? refreshedUser = FirebaseAuth.instance.currentUser;
      if (refreshedUser == null) return false;

      // Verify the user's document still exists in Firestore.
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(refreshedUser.uid)
          .get(const GetOptions(source: Source.server));

      if (!doc.exists) {
        await FirebaseAuth.instance.signOut();
        return false;
      }

      return true;
    } on FirebaseAuthException {
      await FirebaseAuth.instance.signOut();
      return false;
    } on FirebaseException catch (e) {
      if (e.code == 'unavailable') {
        try {
          final cachedDoc = await FirebaseFirestore.instance
              .collection('users')
              .doc(currentUser.uid)
              .get(const GetOptions(source: Source.cache));
          return cachedDoc.exists;
        } catch (_) {
          return false;
        }
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4FBF8),
      body: SizedBox.expand(
        child: Image.asset(
          'assets/images/splash_screen.png',
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
