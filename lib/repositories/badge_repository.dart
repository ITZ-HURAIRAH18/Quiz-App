import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart' as fs;

import '../core/constants/app_constants.dart';
import '../core/errors/failure.dart';
import '../models/badge_model.dart';
import '../models/user_model.dart';
import '../services/firebase/firestore_service.dart';

class BadgeRepository {
  final FirestoreService _firestoreService;

  BadgeRepository({
    required FirestoreService firestoreService,
  }) : _firestoreService = firestoreService;

  Future<Either<Failure, List<BadgeModel>>> checkAndAwardBadges(
    String userId,
    UserModel user,
  ) async {
    try {
      final newlyAwarded = <BadgeModel>[];
      final existingBadgeIds = user.badges.toSet();

      for (final entry in AppConstants.badgeDefinitions.entries) {
        final badgeId = entry.key;
        if (existingBadgeIds.contains(badgeId)) continue;

        final def = entry.value;
        final req = def['requirement'] as Map<String, dynamic>;
        final type = req['type'] as String;
        final count = req['count'] as int;

        bool met = false;

        switch (type) {
          case 'quizzes_completed':
            met = user.completedQuizzes >= count;
            break;
          case 'login_streak':
            met = user.streak >= count;
            break;
          case 'level':
            met = user.level >= count;
            break;
          case 'perfect_scores':
            final results = await _firestoreService.queryCollection(
              collection: 'results',
              where: [QueryFilter(field: 'userId', value: user.uid)],
            );
            met =
                results.any((r) => (r['percentage'] as num?)?.toDouble() == 100.0);
            break;
          default:
            break;
        }

        if (met) {
          final badge = BadgeModel(
            id: badgeId,
            name: def['name'] as String,
            description: def['description'] as String,
            icon: def['icon'] as String,
            requirement: type,
            requirementValue: count,
            unlockedAt: DateTime.now(),
            isUnlocked: true,
          );
          newlyAwarded.add(badge);
        }
      }

      if (newlyAwarded.isNotEmpty) {
        await _firestoreService.updateDocument(
          collection: 'users',
          docId: userId,
          data: <String, dynamic>{
            'badges': fs.FieldValue.arrayUnion(
              newlyAwarded.map((b) => b.id).toList(),
            ),
          },
        );

        for (final badge in newlyAwarded) {
          final badgeData = badge.toFirestore();
          badgeData['userId'] = userId;
          await _firestoreService.createDocument(
            collection: 'badges',
            docId: '${badge.id}_$userId',
            data: badgeData,
          );
        }
      }

      return Right(newlyAwarded);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to check badges: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, List<BadgeModel>>> getUserBadges(
    String userId,
  ) async {
    try {
      final docs = await _firestoreService.queryCollection(
        collection: 'badges',
        where: [QueryFilter(field: 'userId', value: userId)],
      );

      final badges = docs.map((doc) => BadgeModel.fromJson(doc)).toList();
      return Right(badges);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load badges: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, BadgeModel?>> getBadgeById(String badgeId) async {
    try {
      final definition = AppConstants.badgeDefinitions[badgeId];
      if (definition == null) {
        return const Right(null);
      }

      final req = definition['requirement'] as Map<String, dynamic>;
      final badge = BadgeModel(
        id: badgeId,
        name: definition['name'] as String,
        description: definition['description'] as String,
        icon: definition['icon'] as String,
        requirement: req['type'] as String,
        requirementValue: req['count'] as int,
      );

      return Right(badge);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to get badge: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> awardBadge(
    String userId,
    BadgeModel badge,
  ) async {
    try {
      await _firestoreService.updateDocument(
        collection: 'users',
        docId: userId,
        data: <String, dynamic>{
          'badges': fs.FieldValue.arrayUnion([badge.id]),
        },
      );

      final badgeData = badge.toFirestore();
      badgeData['userId'] = userId;
      await _firestoreService.createDocument(
        collection: 'badges',
        docId: '${badge.id}_$userId',
        data: badgeData,
      );

      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to award badge: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Stream<List<BadgeModel>> streamUserBadges(String userId) {
    return _firestoreService
        .streamCollection(
          collection: 'badges',
          where: [QueryFilter(field: 'userId', value: userId)],
        )
        .map((docs) => docs.map((doc) => BadgeModel.fromJson(doc)).toList())
        .handleError((error, stackTrace) => <BadgeModel>[]);
  }
}
