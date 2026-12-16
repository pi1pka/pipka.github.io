import 'package:flutter/material.dart';

class FutureDemoPage extends StatelessWidget {
  const FutureDemoPage({super.key});

  Future<String> getData() async {
    await Future.delayed(const Duration(seconds: 3));
    return 'Данные загружены!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FutureBuilder'),
      ),
      body: Center(
        child: FutureBuilder<String>(
          future: getData(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            if (snapshot.hasError) {
              return const Text('Ошибка загрузки');
            }

            return Text(snapshot.data ?? 'Нет данных');
          },
        ),
      ),
    );
  }
}