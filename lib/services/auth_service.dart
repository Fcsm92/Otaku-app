import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<User?> registerWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? user = result.user;

      if (user != null) {
        // Ajouter les détails de l'utilisateur dans Firestore
        await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
          'email': user.email,
          'nom': user.email?.split(
            '@',
          )[0], // Utiliser la partie avant '@' comme nom d'affichage
          'createdAt': FieldValue.serverTimestamp(),
          'preferences': {
            'theme': 'dark',
            'language': 'fr',
          }, // Défaut selon votre application
        });
      }
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<User?> signInWithEmailAndPassword(
    String email,
    String password,
  ) async {
    try {
      UserCredential result = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return result.user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<User?> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      final GoogleSignInAuthentication googleAuth =
          await googleUser!.authentication;

      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      UserCredential result = await _auth.signInWithCredential(credential);
      User? user = result.user;

      if (user != null) {
        // Vérifiez si l'utilisateur existe déjà dans Firestore
        var userDoc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (!userDoc.exists) {
          // Ajouter les détails de l'utilisateur dans Firestore s'ils n'existent pas déjà
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
                'email': user.email,
                'nom': user.displayName ?? user.email?.split('@')[0],
                'createdAt': FieldValue.serverTimestamp(),
                'preferences': {'theme': 'dark', 'language': 'fr'},
              });
        }
      }
      return user;
    } catch (e) {
      print(e.toString());
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      // Déconnexion Firebase
      await _auth.signOut();
      // Déconnexion Google si connecté via GoogleSignIn
      try {
        final google = GoogleSignIn();
        if (await google.isSignedIn()) {
          await google.signOut();
          await google.disconnect();
        }
      } catch (_) {
        // Ignore silencieusement si GoogleSignIn n'est pas initialisé/utilisé
      }
    } catch (e) {
      print(e.toString());
    }
  }

  Stream<User?> get authStateChanges => _auth.authStateChanges();
}
