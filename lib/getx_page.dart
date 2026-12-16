import 'package:flutter/material.dart';
import 'package:get/get.dart';

class GetxPage extends StatelessWidget {
  GetxPage({super.key});

  final count = 0.obs;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GetX'),
      ),
      body: Center(
        child: Obx(() {
          return Text(
            'Счётчик: $count',
            style: const TextStyle(fontSize: 26),
          );
        }),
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
      color: Colors.black,
    ),
  ),
),
    );
  }
}