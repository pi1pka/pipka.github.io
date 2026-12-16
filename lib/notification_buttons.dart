import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_functions/cloud_functions.dart';

import 'notification_stub.dart'
    if (dart.library.js_interop) 'notification_web.dart';

class NotificationButtons extends StatefulWidget {
  const NotificationButtons({super.key});

  @override
  State<NotificationButtons> createState() => _NotificationButtonsState();
}

class _NotificationButtonsState extends State<NotificationButtons> {
  bool loading = false;

  void showResult(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<void> localNotification() async {
    try {
      final result = await showLocal();
      showResult(result);
    } catch (e) {
      showResult('Ошибка: $e');
    }
  }

  Future<void> pushNotification() async {
    if (loading) return;

    if (FirebaseAuth.instance.currentUser == null) {
      showResult('Сначала войдите через Firebase');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      final token = await getToken();

      final function = FirebaseFunctions.instance.httpsCallable(
        'sendDemoPush',
      );

      await function.call({
        'token': token,
      });

      showResult('Push-уведомление отправлено');
    } catch (e) {
      showResult('Ошибка: $e');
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
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 10,
      runSpacing: 10,
      children: [
        ElevatedButton(
          onPressed: localNotification,
          child: const Text('Локальное уведомление'),
        ),
        ElevatedButton(
          onPressed: loading ? null : pushNotification,
          child: Text(
            loading ? 'Отправка...' : 'Push FCM',
          ),
        ),
      ],
    );
  }
}