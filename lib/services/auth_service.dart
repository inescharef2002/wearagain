import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static User? get currentUser => _auth.currentUser;

  // ---------------- SIGN IN ----------------
  static Future<User?> signIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user!;
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (!userDoc.exists) {
        await _createUserProfile(
          uid: user.uid,
          name: user.displayName ?? 'Utilisateur',
          city: "Tunis",
          email: user.email ?? email,
        );
      }

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // ---------------- SIGN UP ----------------
  static Future<User?> signUp(String email, String password, String name, String city) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      final user = credential.user!;

      // update auth profile (utile Web)
      await user.updateDisplayName(name);

      await _createUserProfile(
        uid: user.uid,
        name: name,
        city: city,
        email: email,
      );

      return user;
    } catch (e) {
      rethrow;
    }
  }

  // ---------------- LOG OUT ----------------
  static Future<void> signOut() async => _auth.signOut();

  // ---------------- PRIVATE HELPERS ----------------
  static Future<void> _createUserProfile({
    required String uid,
    required String name,
    required String city,
    required String email,
  }) async {
    await _firestore.collection('users').doc(uid).set({
      'name': name,
      'city': city,
      'email': email,
      'photoUrl': null,
      'annoncesCount': 0,
      'favorites': [],
      'createdAt': FieldValue.serverTimestamp(),
    });
  }
}
