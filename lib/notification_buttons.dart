import 'package:flutter/material.dart';

import 'notification_stub.dart'
    if (dart.library.js_interop) 'notification_web.dart';

class NotificationButtons extends StatefulWidget {
  const NotificationButtons({super.key});

  @override
  State<NotificationButtons> createState() => _NotificationButtonsState();
}

class _NotificationButtonsState extends State<NotificationButtons> {
  bool loading = false;

  Future<void> sendNotification() async {
    setState(() {
      loading = true;
    });

    try {
      final result = await showLocal();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result)),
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
      onPressed: loading ? null : sendNotification,
      child: Text(
        loading
            ? 'Загрузка...'
            : 'Получить уведомление ^^',
      ),
    );
  }
}