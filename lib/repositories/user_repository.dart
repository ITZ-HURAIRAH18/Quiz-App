import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart' as fs;

import '../core/constants/app_constants.dart';
import '../core/errors/failure.dart';
import '../core/utils/helpers.dart';
import '../models/user_model.dart';
import '../services/firebase/firestore_service.dart';
import '../services/firebase/storage_service.dart';
import '../services/storage/local_storage_service.dart';

class UserRepository {
  final FirestoreService _firestoreService;
  final LocalStorageService _localStorageService;
  final StorageService _storageService;

  UserRepository({
    required FirestoreService firestoreService,
    required LocalStorageService localStorageService,
    required StorageService storageService,
  })  : _firestoreService = firestoreService,
        _localStorageService = localStorageService,
        _storageService = storageService;

  Future<Either<Failure, UserModel?>> getUserProfile(String userId) async {
    try {
      final doc = await _firestoreService.getDocument('users', userId);
      if (!doc.exists) {
        return const Right(null);
      }
      return Right(UserModel.fromJson(doc.data()!));
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load profile: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> updateUserProfile(
    String userId,
    UserModel data,
  ) async {
    try {
      await _firestoreService.updateDocument(
        collection: 'users',
        docId: userId,
        data: data.toJson(),
      );
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to update profile: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> updateXP(
    String userId,
    int xp,
  ) async {
    try {
      await _firestoreService.incrementField('users', userId, 'xp', xp);

      final doc = await _firestoreService.getDocument('users', userId);
      if (doc.exists) {
        final currentXp = (doc.data()!['xp'] as num?)?.toInt() ?? 0;
        final newLevel = getLevelFromXP(currentXp);
        await _firestoreService.updateDocument(
          collection: 'users',
          docId: userId,
          data: {'level': newLevel},
        );
      }

      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to update XP: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, int>> updateStreak(String userId) async {
    try {
      final doc = await _firestoreService.getDocument('users', userId);
      if (!doc.exists) {
        return const Left(DatabaseFailure(message: 'User not found'));
      }

      final data = doc.data()!;
      final lastLoginTimestamp = data['lastLogin'] as fs.Timestamp?;
      final lastLogin = lastLoginTimestamp?.toDate();
      final today = DateTime.now();
      final todayDate = DateTime(today.year, today.month, today.day);
      int newStreak;

      if (lastLogin == null) {
        newStreak = 1;
      } else {
        final lastLoginDate =
            DateTime(lastLogin.year, lastLogin.month, lastLogin.day);
        final difference = todayDate.difference(lastLoginDate).inDays;

        if (difference == 0) {
          final existingStreak = (data['streak'] as num?)?.toInt() ?? 0;
          newStreak = existingStreak;
        } else if (difference == 1) {
          newStreak = ((data['streak'] as num?)?.toInt() ?? 0) + 1;
        } else {
          newStreak = 1;
        }
      }

      await _firestoreService.updateDocument(
        collection: 'users',
        docId: userId,
        data: {
          'streak': newStreak,
          'lastLogin': fs.Timestamp.now(),
        },
      );

      await _firestoreService.incrementField(
        'users',
        userId,
        'xp',
        AppConstants.xpValues['dailyLogin']!,
      );

      await _localStorageService.setString(
        AppConstants.sharedPrefKeys['lastLoginDate']!,
        todayDate.toIso8601String(),
      );

      return Right(newStreak);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to update streak: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, Map<String, dynamic>>> getUserStats(
    String userId,
  ) async {
    try {
      final doc = await _firestoreService.getDocument('users', userId);
      if (!doc.exists) {
        return const Left(DatabaseFailure(message: 'User not found'));
      }

      final user = UserModel.fromJson(doc.data()!);

      final resultsDocs = await _firestoreService.queryCollection(
        collection: 'results',
        where: [QueryFilter(field: 'userId', value: userId)],
      );

      int totalCorrect = 0;
      int totalQuestions = 0;
      int highestScore = 0;
      int totalTimeTaken = 0;

      for (final r in resultsDocs) {
        final correct = (r['correctAnswers'] as num?)?.toInt() ?? 0;
        final total = (r['totalQuestions'] as num?)?.toInt() ?? 0;
        totalCorrect += correct;
        totalQuestions += total;
        final score = (r['score'] as num?)?.toInt() ?? 0;
        if (score > highestScore) highestScore = score;
        totalTimeTaken += (r['timeTaken'] as num?)?.toInt() ?? 0;
      }

      final avgScore = totalQuestions > 0
          ? (totalCorrect / totalQuestions) * 100
          : 0.0;

      final avgTimePerQuiz = resultsDocs.isNotEmpty
          ? totalTimeTaken ~/ resultsDocs.length
          : 0;

      return Right({
        'totalQuizzes': user.completedQuizzes,
        'totalQuestions': totalQuestions,
        'totalCorrect': totalCorrect,
        'averageScore': double.parse(avgScore.toStringAsFixed(1)),
        'highestScore': highestScore,
        'totalXp': user.xp,
        'level': user.level,
        'streak': user.streak,
        'totalTimeTaken': totalTimeTaken,
        'averageTimePerQuiz': avgTimePerQuiz,
        'badgesCount': user.badges.length,
        'totalCategories': _getUniqueCategoriesCount(resultsDocs),
      });
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load stats: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, String>> uploadProfileImage(
    String userId,
    File image,
  ) async {
    try {
      final downloadUrl = await _storageService.uploadProfileImage(
        userId,
        image,
      );

      await _firestoreService.updateDocument(
        collection: 'users',
        docId: userId,
        data: {'photoUrl': downloadUrl},
      );

      return Right(downloadUrl);
    } catch (e, s) {
      return Left(
        NetworkFailure(
          message: 'Failed to upload profile image: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  int _getUniqueCategoriesCount(List<Map<String, dynamic>> results) {
    final categories = results
        .map((r) => r['category'] as String?)
        .where((c) => c != null)
        .toSet();
    return categories.length;
  }
}
