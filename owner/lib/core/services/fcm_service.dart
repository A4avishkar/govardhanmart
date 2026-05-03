import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:get/get.dart';

import '../constants/app_constants.dart';
import 'auth_service.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print('Owner FCM background message: ${message.messageId}');
}

class FCMService extends GetxService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  static const String _ownerOrdersTopic = 'admin_orders';

  Future<void> init() async {
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
    await requestPermission();

    FirebaseMessaging.onMessage.listen((message) {
      final title = message.notification?.title ?? 'Order update';
      final body = message.notification?.body ?? 'Order status changed';
      Get.snackbar(title, body, snackPosition: SnackPosition.TOP);
    });

    _auth.authStateChanges().listen((user) async {
      if (user == null) {
        await _unsubscribeOwnerTopics();
        return;
      }
      await _subscribeOwnerTopics();
      await _saveTokenForOwner(user.uid);
    });

    final currentUid = AuthService.to.uid;
    if (currentUid != null) {
      await _subscribeOwnerTopics();
      await _saveTokenForOwner(currentUid);
    }

    _messaging.onTokenRefresh.listen((_) async {
      final uid = AuthService.to.uid;
      if (uid != null) {
        await _saveTokenForOwner(uid);
      }
    });
  }

  Future<NotificationSettings> requestPermission() async {
    return _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      announcement: false,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
    );
  }

  Future<bool> isPermissionGranted() async {
    final settings = await _messaging.getNotificationSettings();
    return settings.authorizationStatus == AuthorizationStatus.authorized ||
        settings.authorizationStatus == AuthorizationStatus.provisional;
  }

  Future<String?> getToken() async {
    return _messaging.getToken();
  }

  Future<void> ensureOwnerNotificationsEnabled() async {
    final uid = AuthService.to.uid;
    if (uid == null) return;
    await _subscribeOwnerTopics();
    await _saveTokenForOwner(uid);
  }

  Future<void> _saveTokenForOwner(String uid) async {
    final token = await _messaging.getToken();
    if (token == null || token.isEmpty) return;

    final userRef = _firestore.collection(AppConstants.usersCollection).doc(uid);
    await userRef.set({
      'ownerFcmToken': token,
      'ownerFcmTokenUpdatedAt': FieldValue.serverTimestamp(),
      'ownerFcmPlatform': Platform.operatingSystem,
    }, SetOptions(merge: true));
  }

  Future<void> _subscribeOwnerTopics() async {
    await _messaging.subscribeToTopic(_ownerOrdersTopic);
  }

  Future<void> _unsubscribeOwnerTopics() async {
    await _messaging.unsubscribeFromTopic(_ownerOrdersTopic);
  }
}


