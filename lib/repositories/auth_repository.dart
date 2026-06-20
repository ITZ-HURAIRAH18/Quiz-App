import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:cloud_firestore/cloud_firestore.dart' as fs;
import 'package:firebase_core/firebase_core.dart';

import '../core/errors/failure.dart';
import '../models/user_model.dart';
import '../services/auth/auth_service.dart';
import '../services/firebase/firestore_service.dart';

class AuthRepository {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepository({
    required AuthService authService,
    required FirestoreService firestoreService,
  })  : _authService = authService,
        _firestoreService = firestoreService;

  Future<Either<Failure, UserModel>> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final userCred = await _authService.signUp(
        name: name,
        email: email,
        password: password,
      );
      final uid = userCred.user!.uid;
      final now = DateTime.now();

      final userModel = UserModel(
        uid: uid,
        name: name,
        email: email,
        photoUrl: '',
        xp: 0,
        level: 1,
        streak: 0,
        createdAt: now,
        lastLogin: now,
        badges: const [],
        completedQuizzes: 0,
        totalCorrect: 0,
        totalWrong: 0,
        averageScore: 0.0,
      );

      await _firestoreService.createDocument(
        collection: 'users',
        docId: uid,
        data: userModel.toJson(),
      );

      return Right(userModel);
    } on fb.FirebaseAuthException catch (e) {
      return Left(
        AuthFailure(
          message: _mapAuthErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(
        AuthFailure(
          message: _mapFirestoreErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: 'Connection error. Please check your internet and try again.',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, UserModel>> signIn({
    required String email,
    required String password,
  }) async {
    try {
      final userCred = await _authService.signIn(
        email: email,
        password: password,
      );
      final uid = userCred.user!.uid;

      final existing = await _firestoreService.getDocument('users', uid);
      if (!existing.exists) {
        final now = DateTime.now();
        final userModel = UserModel(
          uid: uid,
          name: userCred.user!.displayName ?? 'User',
          email: userCred.user!.email ?? email,
          photoUrl: userCred.user!.photoURL ?? '',
          xp: 0,
          level: 1,
          streak: 0,
          createdAt: now,
          lastLogin: now,
          badges: const [],
          completedQuizzes: 0,
          totalCorrect: 0,
          totalWrong: 0,
          averageScore: 0.0,
        );
        await _firestoreService.createDocument(
          collection: 'users',
          docId: uid,
          data: userModel.toJson(),
        );
        return Right(userModel);
      } else {
        await _firestoreService.updateDocument(
          collection: 'users',
          docId: uid,
          data: {'lastLogin': fs.Timestamp.now()},
        );
        return Right(UserModel.fromJson(existing.data()!));
      }
    } on fb.FirebaseAuthException catch (e) {
      return Left(
        AuthFailure(
          message: _mapAuthErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(
        AuthFailure(
          message: _mapFirestoreErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: 'Connection error. Please check your internet and try again.',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, UserModel>> signInWithGoogle() async {
    try {
      final userCred = await _authService.signInWithGoogle();
      final fb.User fbUser = userCred.user!;
      final uid = fbUser.uid;

      final existing = await _firestoreService.getDocument('users', uid);
      if (existing.exists) {
        await _firestoreService.updateDocument(
          collection: 'users',
          docId: uid,
          data: {'lastLogin': fs.Timestamp.now()},
        );
        return Right(UserModel.fromJson(existing.data()!));
      }

      final now = DateTime.now();
      final userModel = UserModel(
        uid: uid,
        name: fbUser.displayName ?? 'User',
        email: fbUser.email ?? '',
        photoUrl: fbUser.photoURL ?? '',
        xp: 0,
        level: 1,
        streak: 0,
        createdAt: now,
        lastLogin: now,
        badges: const [],
        completedQuizzes: 0,
        totalCorrect: 0,
        totalWrong: 0,
        averageScore: 0.0,
      );

      await _firestoreService.createDocument(
        collection: 'users',
        docId: uid,
        data: userModel.toJson(),
      );

      return Right(userModel);
    } on fb.FirebaseAuthException catch (e) {
      return Left(
        AuthFailure(
          message: _mapAuthErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(
        AuthFailure(
          message: _mapFirestoreErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: 'Connection error. Please check your internet and try again.',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, UserModel>> signInWithApple() async {
    try {
      final userCred = await _authService.signInWithApple();
      final fb.User fbUser = userCred.user!;
      final uid = fbUser.uid;

      final existing = await _firestoreService.getDocument('users', uid);
      if (existing.exists) {
        await _firestoreService.updateDocument(
          collection: 'users',
          docId: uid,
          data: {'lastLogin': fs.Timestamp.now()},
        );
        return Right(UserModel.fromJson(existing.data()!));
      }

      final now = DateTime.now();
      final userModel = UserModel(
        uid: uid,
        name: fbUser.displayName ?? 'User',
        email: fbUser.email ?? '',
        photoUrl: fbUser.photoURL ?? '',
        xp: 0,
        level: 1,
        streak: 0,
        createdAt: now,
        lastLogin: now,
        badges: const [],
        completedQuizzes: 0,
        totalCorrect: 0,
        totalWrong: 0,
        averageScore: 0.0,
      );

      await _firestoreService.createDocument(
        collection: 'users',
        docId: uid,
        data: userModel.toJson(),
      );

      return Right(userModel);
    } on fb.FirebaseAuthException catch (e) {
      return Left(
        AuthFailure(
          message: _mapAuthErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } on FirebaseException catch (e) {
      return Left(
        AuthFailure(
          message: _mapFirestoreErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: 'Connection error. Please check your internet and try again.',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> signOut() async {
    try {
      await _authService.signOut();
      return const Right(null);
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: 'Failed to sign out',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> deleteAccount() async {
    try {
      final user = _authService.currentUser;
      if (user == null) {
        return const Left(AuthFailure(message: 'No authenticated user'));
      }
      final uid = user.uid;

      await _firestoreService.deleteDocument('users', uid);
      await _firestoreService.deleteUserRelatedData(uid);
      await _authService.deleteAccount();

      return const Right(null);
    } on fb.FirebaseAuthException catch (e) {
      return Left(
        AuthFailure(
          message: _mapAuthErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: e.toString(),
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> sendPasswordResetEmail({
    required String email,
  }) async {
    try {
      await _authService.sendPasswordResetEmail(email: email);
      return const Right(null);
    } on fb.FirebaseAuthException catch (e) {
      return Left(
        AuthFailure(
          message: _mapAuthErrorMessage(e.code),
          code: e.code,
          stackTrace: StackTrace.current,
        ),
      );
    } catch (e, s) {
      return Left(
        AuthFailure(
          message: e.toString(),
          stackTrace: s,
        ),
      );
    }
  }

  UserModel? getCurrentUser() {
    final user = _authService.currentUser;
    if (user == null) return null;
    return UserModel(
      uid: user.uid,
      name: user.displayName ?? '',
      email: user.email ?? '',
      photoUrl: user.photoURL ?? '',
      xp: 0,
      level: 1,
      streak: 0,
      createdAt: DateTime.now(),
      lastLogin: DateTime.now(),
      badges: const [],
      completedQuizzes: 0,
      totalCorrect: 0,
      totalWrong: 0,
      averageScore: 0.0,
    );
  }

  Stream<UserModel?> streamUser() {
    return _authService.authStateChanges().asyncMap((fbUser) async {
      if (fbUser == null) return null;
      try {
        final doc = await _firestoreService.getDocument('users', fbUser.uid);
        if (!doc.exists) return null;
        return UserModel.fromJson(doc.data()!);
      } catch (_) {
        return null;
      }
    });
  }

  Future<Either<Failure, UserModel>> _fetchUser(String uid) async {
    try {
      final doc = await _firestoreService.getDocument('users', uid);
      if (!doc.exists) {
        return const Left(DatabaseFailure(message: 'User document not found'));
      }
      return Right(UserModel.fromJson(doc.data()!));
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: e.toString(),
          stackTrace: s,
        ),
      );
    }
  }

  String _mapAuthErrorMessage(String code) {
    switch (code) {
      case 'user-not-found':
        return 'No account found for this email address';
      case 'wrong-password':
        return 'Incorrect password';
      case 'weak-password':
        return 'Password should be at least 6 characters';
      case 'email-already-in-use':
        return 'An account already exists for this email';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This account has been disabled';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later';
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method';
      case 'invalid-credential':
        return 'Invalid email or password';
      default:
        return 'Authentication failed. Please try again';
    }
  }

  String _mapFirestoreErrorMessage(String code) {
    switch (code) {
      case 'unavailable':
        return 'Cannot connect to database. Make sure Firestore is created in Firebase Console → Firestore → Create database.';
      case 'permission-denied':
        return 'Access denied. Please sign out and sign in again.';
      case 'not-found':
        return 'Data not found.';
      case 'deadline-exceeded':
        return 'Request timed out. Check your connection.';
      default:
        return 'Database error. Please try again.';
    }
  }
}
