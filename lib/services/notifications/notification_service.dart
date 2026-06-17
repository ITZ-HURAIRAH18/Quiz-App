import 'package:firebase_messaging/firebase_messaging.dart';
import '../firebase/firestore_service.dart';

@pragma('vm:entry-point')
Future<void> backgroundMessageHandler(RemoteMessage message) async {}

class NotificationService {
  final FirebaseMessaging _messaging;
  final FirestoreService _firestoreService;
  String? _fcmToken;

  NotificationService({
    FirebaseMessaging? messaging,
    FirestoreService? firestoreService,
  })  : _messaging = messaging ?? FirebaseMessaging.instance,
        _firestoreService = firestoreService ?? FirestoreService();

  Future<void> initialize() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: true,
    );

    _fcmToken = await _messaging.getToken();

    FirebaseMessaging.onMessage.listen((message) {});

    FirebaseMessaging.onBackgroundMessage(backgroundMessageHandler);
  }

  Stream<RemoteMessage> onMessageStream() => FirebaseMessaging.onMessage;

  Stream<String> onTokenRefreshStream() => _messaging.onTokenRefresh;

  Future<void> saveTokenToFirestore(String userId) async {
    if (_fcmToken == null) return;
    try {
      await _firestoreService.setDocument(
        'users',
        userId,
        {'fcmToken': _fcmToken},
      );
    } catch (_) {}
  }

  void handleNotificationTap(RemoteMessage message) {
    final route = message.data['route'] as String?;
    if (route != null) {}
  }
}
