import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class GetxPage extends StatefulWidget {
  const GetxPage({super.key});

  @override
  State<GetxPage> createState() => _GetxPageState();
}

class _GetxPageState extends State<GetxPage> {
  final count = 0.obs;
  final message = 'Загрузка...'.obs;
  final requestCount = 0.obs;

  Timer? timer;

  Future<void> getData() async {
    try {
      final response = await http.get(
        Uri.parse('https://httpbin.org/get'),
      );

      if (!mounted) return;

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        message.value = data['url'].toString();
        requestCount.value++;
      } else {
        message.value = 'Ошибка: ${response.statusCode}';
      }
    } catch (e) {
      if (!mounted) return;
      message.value = 'Ошибка соединения';
    }
  }

  @override
  void initState() {
    super.initState();

    getData();

    timer = Timer.periodic(
      const Duration(seconds: 20),
      (timer) {
        getData();
      },
    );
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX и HTTP'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Obx(() {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Счётчик: ${count.value}',
                  style: const TextStyle(fontSize: 26),
                ),

                const SizedBox(height: 30),

                Text(
                  'Ответ сервера:\n${message.value}',
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                Text(
                  'Успешных запросов: ${requestCount.value}',
                  style: const TextStyle(fontSize: 18),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Данные обновляются каждые 20 секунд',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            );
          }),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          count.value++;
        },
        child: const Text(
          '+',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}