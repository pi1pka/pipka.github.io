import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';

class FirebaseDatabaseService {
  final DatabaseReference _usersRef =
      FirebaseDatabase.instance.ref('Users');

  Stream<DatabaseEvent> get usersStream {
    if (FirebaseAuth.instance.currentUser == null) {
      throw StateError('Для чтения данных необходимо войти в аккаунт');
    }

    return _usersRef.onValue;
  }

  Future<void> addUser(String username) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw StateError('Для добавления записи необходимо войти в аккаунт');
    }

    final name = username.trim();

    if (name.isEmpty) {
      throw ArgumentError('Введите имя пользователя');
    }

    await _usersRef.push().set({
      'username': name,
      'role': 'user',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }
}
