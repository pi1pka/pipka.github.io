import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'fcm_service.dart';

import 'notification_stub.dart'
    if (dart.library.js_interop) 'notification_web.dart';

class NotificationButtons extends StatefulWidget {
  const NotificationButtons({super.key});

  @override
  State<NotificationButtons> createState() =>
      _NotificationButtonsState();
}

class _NotificationButtonsState extends State<NotificationButtons> {
  bool loading = false;

  Future<void> getNotification() async {
    setState(() {
      loading = true;
    });

    try {
      final user = FirebaseAuth.instance.currentUser;

      if (user == null) {
        throw Exception('Сначала войдите ');
      }

      // Получаем FCM-токен и сохраняем в базу
      await FcmService.saveToken();

      // Показываем локальное уведомление
      final result = await showLocal();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$result. FCM-токен сохранён'),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: loading ? null : getNotification,
      child: Text(
        loading
            ? 'Загрузка...'
            : 'Получить уведомление ^^',
      ),
    );
  }
}