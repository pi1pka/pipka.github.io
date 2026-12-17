import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'notification_stub.dart'
    if (dart.library.js_interop) 'notification_web.dart';

class FcmService {
  static Future<void> saveToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Сначала войдите через Firebase');
    }

    String? token;

    if (kIsWeb) {
      token = await getToken();
    } else {
      final messaging = FirebaseMessaging.instance;

      final permission = await messaging.requestPermission();

      if (permission.authorizationStatus !=
              AuthorizationStatus.authorized &&
          permission.authorizationStatus !=
              AuthorizationStatus.provisional) {
        throw Exception('Нет разрешения на уведомления');
      }

      token = await messaging.getToken();
    }

    if (token == null || token.isEmpty) {
      throw Exception('Не удалось получить FCM-токен');
    }

    final name = user.displayName?.isNotEmpty == true
        ? user.displayName!
        : user.email?.split('@').first ?? 'Пользователь';

    final database = FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL:
          'https://p1pka-11-default-rtdb.europe-west1.firebasedatabase.app',
    );

    final tokenId = base64Url
        .encode(utf8.encode(token))
        .substring(0, 20);

    await database
        .ref('fcmTokens/${user.uid}/$tokenId')
        .set({
      'name': name,
      'email': user.email ?? '',
      'token': token,
      'updatedAt': ServerValue.timestamp,
    });

    debugPrint('FCM-токен сохранён в Realtime Database');
  }
}