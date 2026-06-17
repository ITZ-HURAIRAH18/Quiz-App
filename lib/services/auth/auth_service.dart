import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class AuthService {
  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;

  AuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
  })  : _auth = auth ?? FirebaseAuth.instance,
        _googleSignIn = googleSignIn ?? GoogleSignIn();

  Future<UserCredential> signUpWithEmail(
      String email, String password, String name) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(name);
      return credential;
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential> signInWithEmail(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  // Aliases used by AuthRepository
  Future<UserCredential> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    return signUpWithEmail(email, password, name);
  }

  Future<UserCredential> signIn({
    required String email,
    required String password,
  }) async {
    return signInWithEmail(email, password);
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) throw AuthException('Google sign in cancelled');
      final auth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        idToken: auth.idToken,
        accessToken: auth.accessToken,
      );
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential> signInWithApple() async {
    try {
      final appleCredential = await SignInWithApple.getAppleIDCredential(
        scopes: [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
      );
      final credential = OAuthProvider('apple.com').credential(
        idToken: appleCredential.identityToken,
        accessToken: appleCredential.authorizationCode,
      );
      return await _auth.signInWithCredential(credential);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    await Future.wait([
      _auth.signOut(),
      _googleSignIn.signOut(),
    ]);
  }

  Future<void> sendPasswordResetEmail({required String email}) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> sendPasswordResetEmailOld(String email) async {
    await sendPasswordResetEmail(email: email);
  }

  Future<void> deleteAccount() async {
    try {
      await _auth.currentUser?.delete();
    } on FirebaseAuthException catch (e) {
      throw _handleAuthException(e);
    }
  }

  User? getCurrentUser() => _auth.currentUser;

  User? get currentUser => _auth.currentUser;

  Stream<User?> idTokenChanges() => _auth.idTokenChanges();

  Stream<User?> authStateChanges() => _auth.authStateChanges();

  AuthException _handleAuthException(FirebaseAuthException e) {
    switch (e.code) {
      case 'invalid-email':
        return AuthException('Invalid email address format');
      case 'user-disabled':
        return AuthException('This account has been disabled');
      case 'user-not-found':
        return AuthException('No account found with this email');
      case 'wrong-password':
        return AuthException('Incorrect password');
      case 'email-already-in-use':
        return AuthException('An account already exists with this email');
      case 'operation-not-allowed':
        return AuthException('This sign-in method is not supported');
      case 'weak-password':
        return AuthException('Password should be at least 6 characters');
      case 'account-exists-with-different-credential':
        return AuthException('An account exists with a different sign-in method');
      case 'invalid-credential':
        return AuthException('Invalid credentials provided');
      case 'requires-recent-login':
        return AuthException('Please sign in again to continue');
      case 'too-many-requests':
        return AuthException('Too many requests. Please try again later');
      case 'network-request-failed':
        return AuthException('Network error. Please check your connection');
      default:
        return AuthException('An unexpected error occurred. Please try again');
    }
  }
}

class AuthException implements Exception {
  final String message;
  const AuthException(this.message);

  @override
  String toString() => message;
}
