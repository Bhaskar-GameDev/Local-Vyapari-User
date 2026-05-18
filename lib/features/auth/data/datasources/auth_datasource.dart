import 'package:firebase_auth/firebase_auth.dart';

import '../../domain/entities/app_user.dart';

class FirebaseAuthDataSource {
  const FirebaseAuthDataSource(this._auth);

  final FirebaseAuth? _auth;

  Stream<AppUser?> watchAuthState() {
    if (_auth == null) {
      return Stream<AppUser?>.value(null);
    }

    return _auth.authStateChanges().map(_mapUser);
  }

  AppUser? get currentUser => _mapUser(_auth?.currentUser);

  Future<AppUser?> signInWithEmailAndPassword(String email, String password) async {
    if (_auth == null) return null;
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return _mapUser(credential.user);
  }

  Future<AppUser?> signUpWithEmailAndPassword(String email, String password, String displayName) async {
    if (_auth == null) return null;
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    if (credential.user != null) {
      await credential.user!.updateDisplayName(displayName);
      await credential.user!.reload();
    }
    return _mapUser(_auth.currentUser);
  }

  Future<AppUser?> signInAnonymously() async {
    if (_auth == null) return null;
    final credential = await _auth.signInAnonymously();
    return _mapUser(credential.user);
  }

  Future<void> signOut() async {
    if (_auth == null) return;
    await _auth.signOut();
  }

  AppUser? _mapUser(User? user) {
    if (user == null) {
      return null;
    }

    return AppUser(
      uid: user.uid,
      email: user.email,
      displayName: user.displayName,
      isAnonymous: user.isAnonymous,
    );
  }
}

