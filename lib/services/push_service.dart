import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// Phone alerts for new announcements. Every phone subscribes to the
/// "announcements" topic; functions/index.js sends to it when an admin posts
/// an announcement with "Send a phone alert" switched on.
class PushService {
  static const topic = 'announcements';

  static Future<void> start() async {
    // Topics are not available on the web version.
    if (kIsWeb) return;
    try {
      final messaging = FirebaseMessaging.instance;
      final settings = await messaging.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) return;
      await messaging.subscribeToTopic(topic);
    } catch (e) {
      debugPrint('Phone alerts unavailable: $e');
    }
  }
}
