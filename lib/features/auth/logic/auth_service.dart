import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';
import '../../../models/app_user.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    // Required for Android to work with Firebase Auth
    scopes: ['email'],
  );

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  /// Sign in with Google (Works on Web and Mobile)
  Future<User?> signInWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // Web: Use GoogleAuthProvider with signInWithProvider
        final GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.setCustomParameters({
          'prompt': 'select_account',
        });
        
        userCredential = await _firebaseAuth.signInWithProvider(googleProvider);
      } else {
        // Mobile: Use google_sign_in package
        final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

        if (googleUser == null) {
          return null; // User cancelled
        }

        final GoogleSignInAuthentication googleAuth =
            await googleUser.authentication;

        final credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );

        userCredential = await _firebaseAuth.signInWithCredential(credential);
      }

      final User? user = userCredential.user;

      if (user != null) {
        await _createOrUpdateUser(user, user.email ?? 'unknown@email.com');
      }

      return user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuth error: ${e.code} - ${e.message}');
      if (e.code == 'admin-restricted-operation') {
        throw Exception(
          'Google Sign-In is not enabled. Enable it in Firebase Console:\n'
          'Authentication → Sign-in method → Google → Enable'
        );
      }
      throw Exception('Sign-In failed: ${e.message}');
    } catch (e) {
      print('Sign-In error: $e');
      throw Exception('Sign-In failed: $e');
    }
  }

  /// Create or update user in Firestore
  Future<void> _createOrUpdateUser(User user, String email) async {
    try {
      final trustTier = _determineTrustTier(email);

      final userDoc = _firestore.collection('users').doc(user.uid);

      await userDoc.set({
        'uid': user.uid,
        'email': email,
        'displayName': user.displayName ?? 'SEJULINKUser',
        'photoURL': user.photoURL,
        'isVerified': trustTier['isVerified'],
        'college': trustTier['college'],
        'createdAt': FieldValue.serverTimestamp(),
        'lastLogin': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e) {
      throw Exception('Failed to create/update user: $e');
    }
  }

  /// Determine Trust Tier based on email domain
  /// NIT Patna (@nitp.ac.in) emails are automatically verified
  Map<String, dynamic> _determineTrustTier(String email) {
    final emailLower = email.toLowerCase();

    // Check for NIT Patna domain
    if (emailLower.endsWith('@nitp.ac.in')) {
      return {'isVerified': true, 'college': 'NIT Patna'};
    }

    // Default for other emails
    return {'isVerified': false, 'college': 'General/Other'};
  }

  /// Get user profile stream
  Stream<AppUser?> userProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((snapshot) {
      if (snapshot.exists) {
        return AppUser.fromFirestore(snapshot);
      }
      return null;
    });
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      if (!kIsWeb) {
        await _googleSignIn.signOut();
      }
      await _firebaseAuth.signOut();
    } catch (e) {
      throw Exception('Sign out failed: $e');
    }
  }

  /// Get current user
  User? get currentUser => _firebaseAuth.currentUser;

  /// Get auth state changes
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();
}
