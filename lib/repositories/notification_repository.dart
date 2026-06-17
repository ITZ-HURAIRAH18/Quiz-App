import 'dart:async';

import '../core/errors/failure.dart';
import '../models/notification_model.dart';
import '../services/firebase/firestore_service.dart';

class NotificationRepository {
  final FirestoreService _firestoreService;

  NotificationRepository({
    required FirestoreService firestoreService,
  }) : _firestoreService = firestoreService;

  Future<Either<Failure, List<NotificationModel>>> getNotifications(
    String userId,
  ) async {
    try {
      final docs = await _firestoreService.queryCollection(
        collection: 'notifications',
        where: [QueryFilter(field: 'userId', value: userId)],
        orderBy: 'createdAt',
        descending: true,
      );

      final notifications =
          docs.map((doc) => NotificationModel.fromJson(doc)).toList();

      return Right(notifications);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to load notifications: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> markAsRead(String notificationId) async {
    try {
      await _firestoreService.updateDocument(
        collection: 'notifications',
        docId: notificationId,
        data: {'isRead': true},
      );
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to mark notification as read: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> markAllAsRead(String userId) async {
    try {
      final docs = await _firestoreService.queryCollection(
        collection: 'notifications',
        where: [
          QueryFilter(field: 'userId', value: userId),
          QueryFilter(field: 'isRead', value: false),
        ],
      );

      final batch = _firestoreService.batch();
      for (final doc in docs) {
        final docId = doc['id'] as String;
        final ref = _firestoreService.docRef('notifications', docId);
        batch.update(ref, {'isRead': true});
      }

      if (docs.isNotEmpty) {
        await batch.commit();
      }

      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to mark all notifications as read: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> addNotification(
    NotificationModel notification,
  ) async {
    try {
      await _firestoreService.createDocument(
        collection: 'notifications',
        docId: notification.id,
        data: notification.toJson(),
      );
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to add notification: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Future<Either<Failure, void>> deleteNotification(
    String notificationId,
  ) async {
    try {
      await _firestoreService.deleteDocument('notifications', notificationId);
      return const Right(null);
    } catch (e, s) {
      return Left(
        DatabaseFailure(
          message: 'Failed to delete notification: ${e.toString()}',
          stackTrace: s,
        ),
      );
    }
  }

  Stream<List<NotificationModel>> streamNotifications(String userId) {
    return _firestoreService
        .streamCollection(
          collection: 'notifications',
          where: [QueryFilter(field: 'userId', value: userId)],
          orderBy: 'createdAt',
          descending: true,
        )
        .map(
          (docs) =>
              docs.map((doc) => NotificationModel.fromJson(doc)).toList(),
        )
        .handleError((error, stackTrace) => <NotificationModel>[]);
  }
}
