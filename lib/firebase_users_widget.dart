import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';

import 'firebase_database_service.dart';

class FirebaseUsersWidget extends StatelessWidget {
  const FirebaseUsersWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final service = FirebaseDatabaseService();

    return StreamBuilder<DatabaseEvent>(
      stream: service.usersStream,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Text('Ошибка загрузки: ${snapshot.error}');
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final data = snapshot.data!.snapshot.value;

        if (data == null) {
          return const Text('Пользователей пока нет');
        }

        final users = <Map<String, dynamic>>[];

        for (final child in snapshot.data!.snapshot.children) {
          final value = child.value;

          if (value is Map) {
            users.add({
              'username': value['username'] ?? '—',
              'role': value['role'] ?? 'user',
              'created_at': value['created_at'] ?? '—',
            });
          }
        }

        if (users.isEmpty) {
          return const Text('Пользователей пока нет');
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Пользователи: ${users.length}',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: DataTable(
                columns: const [
                  DataColumn(label: Text('Логин')),
                  DataColumn(label: Text('Роль')),
                  DataColumn(label: Text('Дата создания')),
                ],
                rows: users.map((user) {
                  return DataRow(
                    cells: [
                      DataCell(Text('${user['username']}')),
                      DataCell(Text('${user['role']}')),
                      DataCell(Text('${user['created_at']}')),
                    ],
                  );
                }).toList(),
              ),
            ),
          ],
        );
      },
    );
  }
}
