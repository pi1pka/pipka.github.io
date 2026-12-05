import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'firebase_auth_service.dart';
import 'firebase_users_widget.dart';

class FirebaseProfilePage extends StatelessWidget {
  const FirebaseProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        body: Center(
          child: Text('Пользователь не авторизован'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Профиль Firebase'),
        backgroundColor: Colors.deepPurple.shade100,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 36,
                child: Icon(Icons.person, size: 40),
              ),
              const SizedBox(height: 20),
              Text(
                user.displayName ?? 'Пользователь',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              Text(user.email ?? 'Email не указан'),
              const SizedBox(height: 32),
              const FirebaseUsersWidget(),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  await FirebaseAuthService().signOut();

                    if (!context.mounted) return;

                    Navigator.of(context).push(
                     MaterialPageRoute(
                     builder: (context) => const FirebaseProfilePage(),
                    ),
                  );

                  if (!context.mounted) return;

                  Navigator.of(context).pop();
                },
                icon: const Icon(Icons.logout),
                label: const Text('Выйти из аккаунта'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
