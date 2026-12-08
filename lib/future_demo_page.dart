import 'package:flutter/material.dart';

class FutureDemoPage extends StatefulWidget {
  const FutureDemoPage({super.key});

  @override
  State<FutureDemoPage> createState() => _FutureDemoPageState();
}

class _FutureDemoPageState extends State<FutureDemoPage> {
  late Future<String> messageFuture;

  @override
  void initState() {
    super.initState();
    messageFuture = loadMessage();
  }

  // Имитируем асинхронную работу в течение 3 секунд.
  Future<String> loadMessage() async {
    await Future.delayed(const Duration(seconds: 3));

    return 'Данные успешно загружены через FutureBuilder!';
  }

  // Запускаем загрузку повторно.
  void reloadMessage() {
    setState(() {
      messageFuture = loadMessage();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FutureBuilder и Snapshot'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FutureBuilder<String>(
                future: messageFuture,
                builder: (context, snapshot) {
                  // Пока Future ещё не завершился.
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Загрузка... Подождите 3 секунды'),
                      ],
                    );
                  }

                  // Если асинхронная операция завершилась ошибкой.
                  if (snapshot.hasError) {
                    return Text(
                      'Ошибка: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    );
                  }

                  // Если данные успешно получены.
                  if (snapshot.hasData) {
                    return Text(
                      snapshot.data!,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    );
                  }

                  return const Text('Данных пока нет');
                },
              ),

              const SizedBox(height: 32),

              FilledButton.icon(
                onPressed: reloadMessage,
                icon: const Icon(Icons.refresh),
                label: const Text('Повторить загрузку'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}