import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart'
    hide OAuthProvider;
import 'package:firebase_database/firebase_database.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart'
    hide User;
import 'firebase_options.dart';
import 'future_demo_page.dart';

//НАСТРОЙКИ

const supabaseUrl =
    'https://ttouujjiszknleriaotc.supabase.co';

const supabaseKey =
    'sb_publishable_G9kvkZ7u_e94QVMM7eNlgA_Sgb9-a7p';

const supabaseCallback =
    'com.example.flutterapp://login-callback';

const firebaseDatabaseUrl =
    'https://p1pka-11-default-rtdb.europe-west1.firebasedatabase.app';

//ЗАПУСК
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await Supabase.initialize(
    url: supabaseUrl,
    publishableKey: supabaseKey,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Firebase & Supabase',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF7655C5),
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      home: const HomePage(),

      // Именованный маршрут на учебный экран.
      routes: {
        '/future-demo': (context) => const FutureDemoPage(),
      },
    );
  }
}

//ВСПОМОГАТЕЛЬНЫЕ ФУНКЦИИ

void showMessage(BuildContext context, String message) {
  if (!context.mounted) return;

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message)),
    );
}

String readableError(Object error) {
  if (error is FirebaseAuthException) {
    return error.message ?? error.code;
  }

  return error.toString();
}

String formatDate(dynamic value) {
  if (value == null) return '—';

  final date = DateTime.tryParse(value.toString());
  if (date == null) return '—';

  final local = date.toLocal();

  String two(int number) {
    return number.toString().padLeft(2, '0');
  }

  return '${two(local.day)}.${two(local.month)}.'
      '${local.year} '
      '${two(local.hour)}:${two(local.minute)}';
}

// ---------------- ГЛАВНЫЙ ЭКРАН ----------------

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Авторизация и база данных'),
          backgroundColor: const Color(0xFFE5D9FA),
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

        // Переход на второй экран через Navigator.pushNamed().
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            Navigator.pushNamed(context, '/future-demo');
          },
          icon: const Icon(Icons.school_outlined),
          label: const Text('FutureBuilder'),
        ),
      ),
    );
  }
}

// ---------------- ФОРМА ЛОГИНА И ПАРОЛЯ ----------------

class UserForm extends StatefulWidget {
  final Future<void> Function(
    String username,
    String password,
  ) onAdd;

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

  bool passwordVisible = false;
  bool saving = false;

  Future<void> submit() async {
    final username = usernameController.text.trim();
    final password = passwordController.text;

    if (username.isEmpty || password.isEmpty) {
      showMessage(
        context,
        'Заполните логин и пароль',
      );
      return;
    }

    setState(() => saving = true);

    try {
      await widget.onAdd(username, password);

      usernameController.clear();
      passwordController.clear();

      if (mounted) {
        showMessage(
          context,
          'Пользователь успешно добавлен!',
        );
      }
    } catch (error) {
      if (mounted) {
        showMessage(
          context,
          'Ошибка: ${readableError(error)}',
        );
      }
    } finally {
      if (mounted) {
        setState(() => saving = false);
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
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 12),

        TextField(
          controller: usernameController,
          decoration: const InputDecoration(
            labelText: 'Логин',
            hintText: 'Введите логин',
            prefixIcon: Icon(Icons.person_outline),
          ),
        ),

        const SizedBox(height: 12),

        TextField(
          controller: passwordController,
          obscureText: !passwordVisible,
          enableSuggestions: false,
          autocorrect: false,
          decoration: InputDecoration(
            labelText: 'Пароль',
            hintText: 'Введите пароль',
            prefixIcon: const Icon(Icons.lock_outline),
            suffixIcon: IconButton(
              tooltip: passwordVisible
                  ? 'Скрыть пароль'
                  : 'Показать пароль',
              icon: Icon(
                passwordVisible
                    ? Icons.visibility_off
                    : Icons.visibility,
              ),
              onPressed: () {
                setState(() {
                  passwordVisible = !passwordVisible;
                });
              },
            ),
          ),
        ),

        const SizedBox(height: 8),

        const Text(
          'Для учебной демонстрации используйте '
          'только вымышленные пароли.',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey,
          ),
        ),

        const SizedBox(height: 16),

        FilledButton.icon(
          onPressed: saving ? null : submit,
          icon: saving
              ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                  ),
                )
              : const Icon(Icons.add),
          label: Text(
            saving ? 'Сохранение...' : widget.buttonText,
          ),
        ),
      ],
    );
  }
}

// ---------------- FIREBASE ----------------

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

  Future<void> firebaseLogin(bool github) async {
    setState(() => loading = true);

    try {
      final auth = FirebaseAuth.instance;

      if (github) {
        final provider = GithubAuthProvider();

        if (kIsWeb) {
          await auth.signInWithPopup(provider);
        } else {
          await auth.signInWithProvider(provider);
        }
      } else if (kIsWeb) {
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

        await auth.signInWithCredential(
          credential,
        );
      }
    } catch (error) {
      if (mounted) {
        showMessage(
          context,
          readableError(error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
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
      'created_at':
          DateTime.now().toUtc().toIso8601String(),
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
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.lock_outline,
                    size: 72,
                    color: Color(0xFF7655C5),
                  ),

                  const SizedBox(height: 20),

                  const Text(
                    'Добро пожаловать!',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  const Text(
                    'Войдите через Firebase',
                  ),

                  const SizedBox(height: 28),

                  FilledButton.icon(
                    onPressed: loading
                        ? null
                        : () => firebaseLogin(false),
                    icon: const Icon(Icons.login),
                    label: const Text(
                      'Войти через Google',
                    ),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton.icon(
                    onPressed: loading
                        ? null
                        : () => firebaseLogin(true),
                    icon: const Icon(Icons.code),
                    label: const Text(
                      'Войти через GitHub',
                    ),
                  ),

                  if (loading) ...[
                    const SizedBox(height: 20),
                    const CircularProgressIndicator(),
                  ],
                ],
              ),
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            ProfileCard(
              service: 'Firebase',
              name:
                  user.displayName ?? 'Пользователь',
              email:
                  user.email ?? 'Email не указан',
              onLogout: () async {
                await FirebaseAuth.instance.signOut();
              },
            ),

            const SizedBox(height: 24),

            UserForm(
              buttonText: 'Добавить в Firebase',
              onAdd: addFirebaseUser,
            ),

            const SizedBox(height: 24),

            const Text(
              'Пользователи Firebase',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 12),

            StreamBuilder<DatabaseEvent>(
              stream: database.ref('Users').onValue,
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Text(
                    'Ошибка чтения: ${snapshot.error}',
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                final rows =
                    <Map<String, dynamic>>[];

                for (final child
                    in snapshot.data!.snapshot.children) {
                  final value = child.value;

                  if (value is Map) {
                    rows.add({
                      'username':
                          value['username']?.toString() ??
                              '—',
                      'password':
                          value['password']?.toString() ??
                              '—',
                      'role':
                          value['role']?.toString() ??
                              'user',
                      'created_at':
                          value['created_at'],
                    });
                  }
                }

                return UsersTable(rows: rows);
              },
            ),
          ],
        );
      },
    );
  }
}

// ---------------- SUPABASE ----------------

class SupabasePage extends StatefulWidget {
  const SupabasePage({super.key});

  @override
  State<SupabasePage> createState() => _SupabasePageState();
}

class _SupabasePageState extends State<SupabasePage> {
  final client = Supabase.instance.client;

  bool loading = false;
  int refreshCounter = 0;

  late final StreamSubscription<AuthState>
      authSubscription;

  @override
  void initState() {
    super.initState();

    authSubscription =
        client.auth.onAuthStateChange.listen((event) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  Future<void> supabaseLogin(
    OAuthProvider provider,
  ) async {
    setState(() => loading = true);

    try {
      await client.auth.signInWithOAuth(
        provider,
        redirectTo: kIsWeb
            ? Uri.base.toString()
            : supabaseCallback,
      );
    } catch (error) {
      if (mounted) {
        showMessage(
          context,
          readableError(error),
        );
      }
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  Future<List<Map<String, dynamic>>>
      loadSupabaseUsers() async {
    if (client.auth.currentUser == null) {
      return [];
    }

    final response = await client
        .from('Users')
        .select(
          'username, password, role, created_at',
        );

    return List<Map<String, dynamic>>.from(
      response,
    );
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
        refreshCounter++;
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
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.storage_rounded,
                size: 72,
                color: Color(0xFF7655C5),
              ),

              const SizedBox(height: 20),

              const Text(
                'Supabase',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                'Выберите способ авторизации',
              ),

              const SizedBox(height: 28),

              FilledButton.icon(
                onPressed: loading
                    ? null
                    : () => supabaseLogin(
                          OAuthProvider.google,
                        ),
                icon: const Icon(Icons.login),
                label: const Text(
                  'Войти через Google',
                ),
              ),

              const SizedBox(height: 12),

              OutlinedButton.icon(
                onPressed: loading
                    ? null
                    : () => supabaseLogin(
                          OAuthProvider.github,
                        ),
                icon: const Icon(Icons.code),
                label: const Text(
                  'Войти через GitHub',
                ),
              ),

              if (loading) ...[
                const SizedBox(height: 20),
                const CircularProgressIndicator(),
              ],
            ],
          ),
        ),
      );
    }

    final displayName =
        user.userMetadata?['full_name']
                ?.toString() ??
            user.userMetadata?['name']
                ?.toString() ??
            user.email ??
            'Пользователь';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        ProfileCard(
          service: 'Supabase',
          name: displayName,
          email:
              user.email ?? 'Email не указан',
          onLogout: () async {
            await client.auth.signOut();

            if (mounted) {
              setState(() {});
            }
          },
        ),

        const SizedBox(height: 24),

        UserForm(
          buttonText: 'Добавить в Supabase',
          onAdd: addSupabaseUser,
        ),

        const SizedBox(height: 24),

        Row(
          children: [
            const Expanded(
              child: Text(
                'Пользователи Supabase',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            IconButton(
              tooltip: 'Обновить',
              onPressed: () {
                setState(() {
                  refreshCounter++;
                });
              },
              icon: const Icon(
                Icons.refresh,
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        FutureBuilder<
            List<Map<String, dynamic>>>(
          key: ValueKey(refreshCounter),
          future: loadSupabaseUsers(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                'Ошибка чтения: ${snapshot.error}',
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            return UsersTable(
              rows: snapshot.data!,
            );
          },
        ),
      ],
    );
  }
}

// ---------------- ПРОФИЛЬ ----------------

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
              radius: 34,
              child: Icon(
                Icons.person,
                size: 38,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              email,
              textAlign: TextAlign.center,
            ),

            const SizedBox(height: 6),

            Text(
              'Авторизация: $service',
              style: const TextStyle(
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 16),

            OutlinedButton.icon(
              onPressed: () async {
                try {
                  await onLogout();
                } catch (error) {
                  if (context.mounted) {
                    showMessage(
                      context,
                      readableError(error),
                    );
                  }
                }
              },
              icon: const Icon(
                Icons.logout,
              ),
              label: const Text('Выйти'),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------- ТАБЛИЦА ПОЛЬЗОВАТЕЛЕЙ ----------------

class UsersTable extends StatelessWidget {
  final List<Map<String, dynamic>> rows;

  const UsersTable({
    super.key,
    required this.rows,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Записей пока нет',
        ),
      );
    }

    return Column(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Text(
          'Всего записей: ${rows.length}',
        ),

        const SizedBox(height: 12),

        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            columns: const [
              DataColumn(
                label: Text('Логин'),
              ),
              DataColumn(
                label: Text('Пароль'),
              ),
              DataColumn(
                label: Text('Роль'),
              ),
              DataColumn(
                label: Text('Дата'),
              ),
            ],

            rows: rows.map((row) {
              return DataRow(
                cells: [
                  DataCell(
                    Text(
                      '${row['username'] ?? '—'}',
                    ),
                  ),
                  DataCell(
                    Text(
                      '${row['password'] ?? '—'}',
                    ),
                  ),
                  DataCell(
                    Text(
                      '${row['role'] ?? 'user'}',
                    ),
                  ),
                  DataCell(
                    Text(
                      formatDate(
                        row['created_at'],
                      ),
                    ),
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
