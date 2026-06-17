import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' as fs;

import '../core/errors/failure.dart';
import '../models/leaderboard_entry.dart';
import '../services/firebase/firestore_service.dart';

class LeaderboardRepository {
  final FirestoreService _firestoreService;

  LeaderboardRepository({
    required FirestoreService firestoreService,
  }) : _firestoreService = firestoreService;

  Future<Either<Failure, List<LeaderboardEntry>>> getGlobalLeaderboard() async {
    try {
      final docs = await _firestoreService.queryCollection(
        collection: 'users',
        orderBy: 'xp',
        descending: true,
      );

      final entries = docs.asMap().entries.map((entry) {
        final rank = entry.key + 1;
        final data = entry.value;
        final base = LeaderboardEntry.fromJson(data);
        return LeaderboardEntry(
          id: base.id,
          userId: base.userId,
          userName: base.userName,
          userPhotoUrl: base.userPhotoUrl,
          xp: base.xp,
          level: base.level,
          score: base.score,
          rank: rank,
          category: base.category,
          timePeriod: base.timePeriod,
        );
      }).toList();

      return Right(entries);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load global leaderboard: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, List<LeaderboardEntry>>> getCategoryLeaderboard(
    String category,
  ) async {
    try {
      final docs = await _firestoreService.queryCollection(
        collection: 'leaderboards',
        where: [QueryFilter(field: 'category', value: category)],
        orderBy: 'score',
        descending: true,
      );

      final entries = docs.asMap().entries.map((entry) {
        final rank = entry.key + 1;
        final data = entry.value;
        final base = LeaderboardEntry.fromJson(data);
        return LeaderboardEntry(
          id: base.id,
          userId: base.userId,
          userName: base.userName,
          userPhotoUrl: base.userPhotoUrl,
          xp: base.xp,
          level: base.level,
          score: base.score,
          rank: rank,
          category: base.category,
          timePeriod: base.timePeriod,
        );
      }).toList();

      return Right(entries);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load category leaderboard: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, List<LeaderboardEntry>>> getWeeklyLeaderboard() async {
    try {
      final weekAgo = DateTime.now().subtract(const Duration(days: 7));

      final docs = await _firestoreService.queryCollection(
        collection: 'leaderboards',
        where: [
          QueryFilter(field: 'timePeriod', value: 'weekly'),
        ],
        orderBy: 'score',
        descending: true,
      );

      final entries = docs.asMap().entries.map((entry) {
        final rank = entry.key + 1;
        final data = entry.value;
        final base = LeaderboardEntry.fromJson(data);
        return LeaderboardEntry(
          id: base.id,
          userId: base.userId,
          userName: base.userName,
          userPhotoUrl: base.userPhotoUrl,
          xp: base.xp,
          level: base.level,
          score: base.score,
          rank: rank,
          category: base.category,
          timePeriod: base.timePeriod,
        );
      }).toList();

      return Right(entries);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load weekly leaderboard: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, List<LeaderboardEntry>>> getMonthlyLeaderboard() async {
    try {
      final monthAgo = DateTime.now().subtract(const Duration(days: 30));

      final docs = await _firestoreService.queryCollection(
        collection: 'leaderboards',
        where: [
          QueryFilter(field: 'timePeriod', value: 'monthly'),
        ],
        orderBy: 'score',
        descending: true,
      );

      final entries = docs.asMap().entries.map((entry) {
        final rank = entry.key + 1;
        final data = entry.value;
        final base = LeaderboardEntry.fromJson(data);
        return LeaderboardEntry(
          id: base.id,
          userId: base.userId,
          userName: base.userName,
          userPhotoUrl: base.userPhotoUrl,
          xp: base.xp,
          level: base.level,
          score: base.score,
          rank: rank,
          category: base.category,
          timePeriod: base.timePeriod,
        );
      }).toList();

      return Right(entries);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load monthly leaderboard: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, int>> getUserRank(String userId) async {
    try {
      final userDoc = await _firestoreService.getDocument('users', userId);
      if (!userDoc.exists) {
        return const Left(DatabaseFailure(message: 'User not found'));
      }

      final userData = userDoc.data()!;
      final userXp = (userData['xp'] as num?)?.toInt() ?? 0;

      final docs = await _firestoreService.queryCollection(
        collection: 'users',
        orderBy: 'xp',
        descending: true,
      );

      final rank = docs.indexWhere((doc) => doc['uid'] == userId) + 1;

      return Right(rank > 0 ? rank : docs.length + 1);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get user rank: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> updateLeaderboard(
    String userId, {
    int? score,
    String? category,
  }) async {
    try {
      final userDoc = await _firestoreService.getDocument('users', userId);
      if (!userDoc.exists) {
        return const Left(DatabaseFailure(message: 'User not found'));
      }

      final userData = userDoc.data()!;
      final batch = _firestoreService.batch();

      final globalRef = _firestoreService.docRef('users', userId);
      batch.update(globalRef, <String, Object?>{
        'xp': score ?? userData['xp'],
      });

      if (category != null) {
        final categoryDocId = '${category}_$userId';
        final categoryRef = _firestoreService.docRef(
          'leaderboards',
          categoryDocId,
        );
        batch.set(categoryRef, <String, Object?>{
          'userId': userId,
          'userName': userData['name'] ?? userData['userName'] ?? '',
          'userPhotoUrl': userData['photoUrl'] ?? userData['userPhotoUrl'] ?? '',
          'xp': userData['xp'],
          'level': userData['level'],
          'score': score ?? userData['xp'],
          'category': category,
          'timePeriod': 'category',
          'updatedAt': fs.FieldValue.serverTimestamp(),
        });
      }

      final now = DateTime.now();
      final weekStart =
          now.subtract(Duration(days: now.weekday - 1));
      final weekStartStr = weekStart.toIso8601String().substring(0, 10);

      final weeklyDocId = 'weekly_${userId}_$weekStartStr';
      final weeklyRef = _firestoreService.docRef('leaderboards', weeklyDocId);
      batch.set(weeklyRef, <String, Object?>{
        'userId': userId,
        'userName': userData['name'] ?? userData['userName'] ?? '',
        'userPhotoUrl': userData['photoUrl'] ?? userData['userPhotoUrl'] ?? '',
        'xp': userData['xp'],
        'level': userData['level'],
        'score': score ?? userData['xp'],
        'timePeriod': 'weekly',
        'category': category,
        'updatedAt': fs.FieldValue.serverTimestamp(),
      });

      final monthStart = DateTime(now.year, now.month, 1);
      final monthStartStr = monthStart.toIso8601String().substring(0, 7);

      final monthlyDocId = 'monthly_${userId}_$monthStartStr';
      final monthlyRef =
          _firestoreService.docRef('leaderboards', monthlyDocId);
      batch.set(monthlyRef, <String, Object?>{
        'userId': userId,
        'userName': userData['name'] ?? userData['userName'] ?? '',
        'userPhotoUrl': userData['photoUrl'] ?? userData['userPhotoUrl'] ?? '',
        'xp': userData['xp'],
        'level': userData['level'],
        'score': score ?? userData['xp'],
        'timePeriod': 'monthly',
        'category': category,
        'updatedAt': fs.FieldValue.serverTimestamp(),
      });

      await batch.commit();

      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to update leaderboard: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Stream<List<LeaderboardEntry>> streamLeaderboard(
    String type, {
    String? category,
  }) {
    Stream<List<Map<String, dynamic>>> stream;

    switch (type) {
      case 'global':
        stream = _firestoreService.streamCollection(
          collection: 'users',
          orderBy: 'xp',
          descending: true,
        );
        break;
      case 'category':
        stream = _firestoreService.streamCollection(
          collection: 'leaderboards',
          where: [QueryFilter(field: 'category', value: category)],
          orderBy: 'score',
          descending: true,
        );
        break;
      case 'weekly':
        stream = _firestoreService.streamCollection(
          collection: 'leaderboards',
          where: [QueryFilter(field: 'timePeriod', value: 'weekly')],
          orderBy: 'score',
          descending: true,
        );
        break;
      case 'monthly':
        stream = _firestoreService.streamCollection(
          collection: 'leaderboards',
          where: [QueryFilter(field: 'timePeriod', value: 'monthly')],
          orderBy: 'score',
          descending: true,
        );
        break;
      default:
        stream = _firestoreService.streamCollection(
          collection: 'users',
          orderBy: 'xp',
          descending: true,
        );
    }

    return stream.map((docs) {
      return docs.asMap().entries.map((entry) {
        final rank = entry.key + 1;
        final data = entry.value;
        final base = LeaderboardEntry.fromJson(data);
        return LeaderboardEntry(
          id: base.id,
          userId: base.userId,
          userName: base.userName,
          userPhotoUrl: base.userPhotoUrl,
          xp: base.xp,
          level: base.level,
          score: base.score,
          rank: rank,
          category: base.category,
          timePeriod: base.timePeriod,
        );
      }).toList();
    }).handleError((error, stackTrace) {
      return <LeaderboardEntry>[];
    });
  }
}
