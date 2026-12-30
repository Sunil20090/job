import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:google_sign_in/google_sign_in.dart';

class GoogleAuthService {
  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;
  

  final GoogleSignIn _signIn = GoogleSignIn.instance;
  Future<void> initialize() async {
    await _signIn.initialize(
      // serverClientId: '1026741914212-4ctsd27p3ftfemm9106i60dn6ap8es13.apps.googleusercontent.com',
      serverClientId: "412811864992-fl6qe2otgkrhod85g8u4shq710558sr6.apps.googleusercontent.com"
     
    );
  }

 Future<UserCredential?> signInWithGoogle() async {
    try {
  GoogleSignIn.instance;
      final GoogleSignInAccount googleUser = await _signIn!.authenticate();
      final GoogleSignInAuthentication googleAuth = googleUser.authentication;

      if (googleAuth.idToken == null) {
        throw Exception('Google ID token is null');
      }

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      return await _firebaseAuth.signInWithCredential(credential);
    } on GoogleSignInException catch (e) {
      debugPrint(
        'Google Sign-In Error: '
        'code=${e.code}, '
        'description=${e.description}',
      );
      rethrow;
    } catch (e) {
      debugPrint('Google Sign-In Error: $e');
      rethrow;
    }
  }

  Future<void> signOut() async {
    try {
      await _signIn.signOut();
    } catch (e) {
      debugPrint('Google sign out error: $e');
    }

    await _firebaseAuth.signOut();
  }

  User? get currentUser => _firebaseAuth.currentUser;
}
