import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide OAuthProvider;
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart' hide User;
import 'package:sentry_flutter/sentry_flutter.dart';

import 'firebase_options.dart';
import 'future_demo_page.dart';
import 'getx_page.dart';
import 'shared_prefs_page.dart';
import 'notification_buttons.dart';
import 'firestore_page.dart';
import 'images_page.dart';
import 'fcm_service.dart';

const supabaseUrl = 'https://ttouujjiszknleriaotc.supabase.co';

const supabaseKey =
    'sb_publishable_G9kvkZ7u_e94QVMM7eNlgA_Sgb9-a7p';

const supabaseCallback = 'com.example.flutterapp://login-callback';

const firebaseDatabaseUrl =
    'https://p1pka-11-default-rtdb.europe-west1.firebasedatabase.app';

const glitchtipDsn =
    'https://ad7ae5c45aaf473c81b6d0973bdd4216@app.glitchtip.com/30732';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SentryFlutter.init(
    (options) {
      options.dsn = glitchtipDsn;
      options.tracesSampleRate = 0.01;
      options.enableAutoSessionTracking = false;
      options.sendDefaultPii = false;
    },
    appRunner: () async {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseKey,
      );

      runApp(const MyApp());
    },
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase и Supabase',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const HomePage(),
      routes: {
        '/future': (context) => const FutureDemoPage(),
        '/getx': (context) => const GetxPage(),
        '/shared': (context) => const SharedPrefsPage(),
        '/firestore': (context) => const FirestorePage(),
        '/images': (context) => const ImagesPage(),
      },
    );
  }
}

void showMessage(BuildContext context, String message) {
  if (!context.mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message)),
    );
}

String getError(Object error) {
  if (error is FirebaseAuthException) {
    return error.message ?? error.code;
  }

  return error.toString();
}

String formatDate(dynamic value) {
  if (value == null) return '-';

  final date = DateTime.tryParse(value.toString());

  if (date == null) return '-';

  final local = date.toLocal();

  String two(int number) {
    return number.toString().padLeft(2, '0');
  }

  return '${two(local.day)}.${two(local.month)}.'
      '${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}

// Главный экран

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  Future<void> testGlitchtip(BuildContext context) async {
    try {
      throw Exception('Тестовая ошибка Flutter');
    } catch (error, stackTrace) {
      await Sentry.captureException(
        error,
        stackTrace: stackTrace,
      );

      if (context.mounted) {
        showMessage(context, 'Тестовая ошибка отправлена в GlitchTip');
      }
    }
  }

  void openTasks(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              const ListTile(
                title: Text(
                  'Задания Flutter',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              ListTile(
                title: const Text('FutureBuilder'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.pushNamed(context, '/future');
                },
              ),

              ListTile(
                title: const Text('GetX и HTTP'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.pushNamed(context, '/getx');
                },
              ),

              ListTile(
                title: const Text('SharedPreferences'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.pushNamed(context, '/shared');
                },
              ),

              ListTile(
                title: const Text('Cloud Firestore'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.pushNamed(context, '/firestore');
                },
              ),

              ListTile(
                title: const Text('Изображения'),
                onTap: () {
                  Navigator.pop(sheetContext);
                  Navigator.pushNamed(context, '/images');
                },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Авторизация и база данных'),
          backgroundColor: Colors.deepPurple.shade100,
          actions: [
            TextButton(
              onPressed: () {
                testGlitchtip(context);
              },
              child: const Text('GlitchTip'),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(
                text: 'Firebase',
                icon: Icon(Icons.local_fire_department),
              ),
              Tab(
                text: 'Supabase',
                icon: Icon(Icons.storage),
              ),
            ],
          ),
        ),

        body: const TabBarView(
          children: [
            FirebasePage(),
            SupabasePage(),
          ],
        ),

        bottomNavigationBar: const SafeArea(
          child: Padding(
            padding: EdgeInsets.all(10),
            child: NotificationButtons(),
          ),
        ),

        floatingActionButton: FloatingActionButton.extended(
          heroTag: 'tasks',
          onPressed: () {
            openTasks(context);
          },
          label: const Text('Задания'),
        ),
      ),
    );
  }
}

// Форма добавления пользователя

class UserForm extends StatefulWidget {
  final Future<void> Function(String, String) onAdd;
  final String buttonText;

  const UserForm({
    super.key,
    required this.onAdd,
    required this.buttonText,
  });

  @override
  State<UserForm> createState() => _UserFormState();
}

class _UserFormState extends State<UserForm> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool showPassword = false;
  bool loading = false;

  Future<void> addUser() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      showMessage(context, 'Введите логин и пароль');
      return;
    }

    setState(() {
      loading = true;
    });

    try {
      await widget.onAdd(username, password);

      usernameController.clear();
      passwordController.clear();

      if (mounted) {
        showMessage(context, 'Пользователь добавлен');
      }
    } catch (error) {
      if (mounted) {
        showMessage(context, 'Ошибка: ${getError(error)}');
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Добавить пользователя',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 15),

        TextField(
          controller: usernameController,
          decoration: const InputDecoration(
            labelText: 'Логин',
            prefixIcon: Icon(Icons.person),
          ),
        ),

        const SizedBox(height: 15),

        TextField(
          controller: passwordController,
          obscureText: !showPassword,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Пароль',
            prefixIcon: const Icon(Icons.lock),
            suffixIcon: IconButton(
              onPressed: () {
                setState(() {
                  showPassword = !showPassword;
                });
              },
              icon: Icon(
                showPassword
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
            ),
          ),
        ),

        const SizedBox(height: 15),

        ElevatedButton(
          onPressed: loading ? null : addUser,
          child: Text(
            loading ? 'Сохранение...' : widget.buttonText,
          ),
        ),
      ],
    );
  }
}

// Firebase

class FirebasePage extends StatefulWidget {
  const FirebasePage({super.key});

  @override
  State<FirebasePage> createState() => _FirebasePageState();
}

class _FirebasePageState extends State<FirebasePage> {
  bool loading = false;

  final database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: firebaseDatabaseUrl,
  );

  Future<void> loginFirebase(bool github) async {
    setState(() {
      loading = true;
    });

    try {
      final auth = FirebaseAuth.instance;

      if (github) {
        final provider = GithubAuthProvider();

        if (kIsWeb) {
          await auth.signInWithPopup(provider);
        } else {
          await auth.signInWithProvider(provider);
        }
      } else {
        if (kIsWeb) {
          await auth.signInWithPopup(
            GoogleAuthProvider(),
          );
        } else {
          final google = GoogleSignIn.instance;

          await google.initialize();

          final account = await google.authenticate();
          final tokens = account.authentication;

          final credential = GoogleAuthProvider.credential(
            idToken: tokens.idToken,
          );

          await auth.signInWithCredential(credential);
        }
      }

      // Сохраняем FCM-токен после успешного входа
      try {
        await FcmService.saveToken();
      } catch (error) {
        debugPrint('Ошибка сохранения FCM-токена: $error');

        if (mounted) {
          showMessage(
            context,
            'Вы вошли, но токен не сохранён: $error',
          );
        }
      }
    } catch (error) {
      if (mounted) {
        showMessage(context, getError(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> addFirebaseUser(
    String username,
    String password,
  ) async {
    if (FirebaseAuth.instance.currentUser == null) {
      throw Exception('Сначала войдите в аккаунт');
    }

    await database.ref('Users').push().set({
      'username': username,
      'password': password,
      'role': 'user',
      'created_at': DateTime.now().toUtc().toIso8601String(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      initialData: FirebaseAuth.instance.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;

        if (user == null) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_fire_department,
                    size: 60,
                    color: Colors.orange,
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Вход через Firebase',
                    style: TextStyle(fontSize: 22),
                  ),

                  const SizedBox(height: 20),

                  ElevatedButton(
                    onPressed: loading
                        ? null
                        : () => loginFirebase(false),
                    child: const Text('Войти через Google'),
                  ),

                  const SizedBox(height: 10),

                  ElevatedButton(
                    onPressed: loading
                        ? null
                        : () => loginFirebase(true),
                    child: const Text('Войти через GitHub'),
                  ),

                  if (loading)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                ],
              ),
            ),
          );
        }

        final username = user.displayName?.isNotEmpty == true
            ? user.displayName!
            : (user.email?.split('@').first ?? 'Пользователь');

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ProfileCard(
              service: 'Firebase',
              name: username,
              email: user.email ?? 'Email не указан',
              onLogout: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),

            const SizedBox(height: 25),

            UserForm(
              buttonText: 'Добавить в Firebase',
              onAdd: addFirebaseUser,
            ),

            const SizedBox(height: 25),

            const Text(
              'Пользователи Firebase',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 15),

            StreamBuilder<DatabaseEvent>(
              stream: database.ref('Users').onValue,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text('Ошибка: ${snapshot.error}');
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final users = <Map<String, dynamic>>[];

                for (final item in snapshot.data!.snapshot.children) {
                  final value = item.value;

                  if (value is Map) {
                    users.add({
                      'username': value['username'] ?? '-',
                      'password': value['password'] ?? '-',
                      'role': value['role'] ?? 'user',
                      'created_at': value['created_at'],
                    });
                  }
                }

                return UsersTable(users: users);
              },
            ),
          ],
        );
      },
    );
  }
}

// Supabase

class SupabasePage extends StatefulWidget {
  const SupabasePage({super.key});

  @override
  State<SupabasePage> createState() => _SupabasePageState();
}

class _SupabasePageState extends State<SupabasePage> {
  final client = Supabase.instance.client;

  bool loading = false;
  int refresh = 0;

  late final StreamSubscription<AuthState> authSubscription;

  @override
  void initState() {
    super.initState();

    authSubscription = client.auth.onAuthStateChange.listen((event) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> loginSupabase(OAuthProvider provider) async {
    setState(() {
      loading = true;
    });

    try {
      await client.auth.signInWithOAuth(
        provider,
        redirectTo: kIsWeb
            ? Uri.base.toString()
            : supabaseCallback,
      );
    } catch (error) {
      if (mounted) {
        showMessage(context, getError(error));
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<List<Map<String, dynamic>>> getSupabaseUsers() async {
    if (client.auth.currentUser == null) {
      return [];
    }

    final response = await client
        .from('Users')
        .select('username, password, role, created_at');

    return List<Map<String, dynamic>>.from(response);
  }

  Future<void> addSupabaseUser(
    String username,
    String password,
  ) async {
    if (client.auth.currentUser == null) {
      throw Exception('Сначала войдите в аккаунт');
    }

    await client.from('Users').insert({
      'username': username,
      'password': password,
      'role': 'user',
    });

    if (mounted) {
      setState(() {
        refresh++;
      });
    }
  }

  @override
  void dispose() {
    authSubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = client.auth.currentUser;

    if (user == null) {
      return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.storage,
                size: 60,
                color: Colors.deepPurple,
              ),

              const SizedBox(height: 20),

              const Text(
                'Вход через Supabase',
                style: TextStyle(fontSize: 22),
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: loading
                    ? null
                    : () => loginSupabase(OAuthProvider.google),
                child: const Text('Войти через Google'),
              ),

              const SizedBox(height: 10),

              ElevatedButton(
                onPressed: loading
                    ? null
                    : () => loginSupabase(OAuthProvider.github),
                child: const Text('Войти через GitHub'),
              ),

              if (loading)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(),
                ),
            ],
          ),
        ),
      );
    }

    final name = user.userMetadata?['full_name']?.toString() ??
        user.userMetadata?['name']?.toString() ??
        user.email ??
        'Пользователь';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProfileCard(
          service: 'Supabase',
          name: name,
          email: user.email ?? 'Email не указан',
          onLogout: () async {
            await client.auth.signOut();
          },
        ),

        const SizedBox(height: 25),

        UserForm(
          buttonText: 'Добавить в Supabase',
          onAdd: addSupabaseUser,
        ),

        const SizedBox(height: 25),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Пользователи Supabase',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              onPressed: () {
                setState(() {
                  refresh++;
                });
              },
              icon: const Icon(Icons.refresh),
            ),
          ],
        ),

        const SizedBox(height: 15),

        FutureBuilder<List<Map<String, dynamic>>>(
          key: ValueKey(refresh),
          future: getSupabaseUsers(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text('Ошибка: ${snapshot.error}');
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return UsersTable(users: snapshot.data!);
          },
        ),
      ],
    );
  }
}

// Карточка профиля

class ProfileCard extends StatelessWidget {
  final String service;
  final String name;
  final String email;
  final Future<void> Function() onLogout;

  const ProfileCard({
    super.key,
    required this.service,
    required this.name,
    required this.email,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(
              radius: 30,
              child: Icon(Icons.person, size: 35),
            ),

            const SizedBox(height: 10),

            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(email),

            const SizedBox(height: 5),

            Text('Авторизация: $service'),

            const SizedBox(height: 15),

            ElevatedButton(
              onPressed: () async {
                try {
                  await onLogout();
                } catch (error) {
                  if (context.mounted) {
                    showMessage(context, getError(error));
                  }
                }
              },
              child: const Text('Выйти'),
            ),
          ],
        ),
      ),
    );
  }
}

// Таблица пользователей

class UsersTable extends StatelessWidget {
  final List<Map<String, dynamic>> users;

  const UsersTable({
    super.key,
    required this.users,
  });

  @override
  Widget build(BuildContext context) {
    if (users.isEmpty) {
      return const Text('Пользователей пока нет');
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Всего записей: ${users.length}'),

        const SizedBox(height: 10),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(label: Text('Логин')),
              DataColumn(label: Text('Пароль')),
              DataColumn(label: Text('Роль')),
              DataColumn(label: Text('Дата')),
            ],
            rows: users.map((user) {
              return DataRow(
                cells: [
                  DataCell(
                    Text('${user['username'] ?? '-'}'),
                  ),
                  DataCell(
                    Text('${user['password'] ?? '-'}'),
                  ),
                  DataCell(
                    Text('${user['role'] ?? 'user'}'),
                  ),
                  DataCell(
                    Text(formatDate(user['created_at'])),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }
}