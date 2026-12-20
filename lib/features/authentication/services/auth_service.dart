//
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
//
// class AuthService {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//
// // User Registration
//   Future<UserCredential> registerUser({
//     required String fullName,
//     required String email,
//     required String password,
//   }) async {
//     // Create account in Firebase Authentication
//     final UserCredential userCredential =
//     await _auth.createUserWithEmailAndPassword(
//       email: email.trim(),
//       password: password,
//     );
//
//     final User user = userCredential.user!;
//
//     final String name = fullName.trim();
//     final String userEmail = email.trim();
//
//     // Update display name
//     await user.updateDisplayName(name);
//
//     // Save user information in both Firestore collections
//     final WriteBatch batch = _firestore.batch();
//
//     batch.set(
//       _firestore.collection('users').doc(user.uid),
//       {
//         'uid': user.uid,
//         'fullName': name,
//         'email': userEmail,
//         'photoUrl': '',
//         'createdAt': FieldValue.serverTimestamp(),
//         'updatedAt': FieldValue.serverTimestamp(),
//       },
//     );
//
//     batch.set(
//       _firestore.collection('publicProfiles').doc(user.uid),
//       {
//         'uid': user.uid,
//         'fullName': name,
//         'email': userEmail,
//         'photoUrl': '',
//         'searchName': name.toLowerCase(),
//         'createdAt': FieldValue.serverTimestamp(),
//         'updatedAt': FieldValue.serverTimestamp(),
//       },
//     );
//
//     await batch.commit();
//
//     return userCredential;
//   }
//
//   // User Login
//   Future<UserCredential> loginUser({
//     required String email,
//     required String password,
//   }) async {
//     return await _auth.signInWithEmailAndPassword(
//       email: email.trim(),
//       password: password,
//     );
//   }
//
//   // Forgot Password
//   Future<void> resetPassword({
//     required String email,
//   }) async {
//     await _auth.sendPasswordResetEmail(
//       email: email.trim(),
//     );
//   }
//
//
//   // User Logout
//   Future<void> logout() async {
//     await _auth.signOut();
//   }
//
//   // Get current logged-in user
//   User? get currentUser => _auth.currentUser;
// }



import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:test_app/service/notification_service.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // User Registration
  Future<UserCredential> registerUser({
    required String fullName,
    required String email,
    required String password,
  }) async {
    // Create account in Firebase Authentication
    final UserCredential userCredential =
    await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    final User user = userCredential.user!;

    final String name = fullName.trim();
    final String userEmail = email.trim();

    // Update display name
    await user.updateDisplayName(name);

    // Save user information in both Firestore collections
    final WriteBatch batch = _firestore.batch();

    batch.set(
      _firestore.collection('users').doc(user.uid),
      {
        'uid': user.uid,
        'fullName': name,
        'email': userEmail,
        'photoUrl': '',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );

    batch.set(
      _firestore.collection('publicProfiles').doc(user.uid),
      {
        'uid': user.uid,
        'fullName': name,
        'email': userEmail,
        'photoUrl': '',
        'searchName': name.toLowerCase(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
    );

    await batch.commit();

    // Save FCM token
    try {
      await NotificationService.saveFcmToken();
    } catch (_) {
      // Token saving failure should not prevent registration.
    }

    return userCredential;
  }

  // User Login
  Future<UserCredential> loginUser({
    required String email,
    required String password,
  }) async {
    final UserCredential userCredential =
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );

    // Save or refresh FCM token
    try {
      await NotificationService.saveFcmToken();
    } catch (_) {
      // Token saving failure should not prevent login.
    }

    return userCredential;
  }

  // Forgot Password
  Future<void> resetPassword({
    required String email,
  }) async {
    await _auth.sendPasswordResetEmail(
      email: email.trim(),
    );
  }

  // User Logout
  Future<void> logout() async {
    try {
      await NotificationService.removeFcmToken();
    } catch (_) {
      // Continue logout even if token removal fails.
    }

    await _auth.signOut();
  }

  // Get current logged-in user
  User? get currentUser => _auth.currentUser;
}
