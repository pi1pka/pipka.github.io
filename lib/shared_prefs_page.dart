import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsPage extends StatefulWidget {
  const SharedPrefsPage({super.key});

  @override
  State<SharedPrefsPage> createState() => _SharedPrefsPageState();
}

class _SharedPrefsPageState extends State<SharedPrefsPage> {
  final controller = TextEditingController();
  final prefs = SharedPreferencesAsync();

  String savedName = '';

  @override
  void initState() {
    super.initState();
    loadName();
  }

  Future<void> loadName() async {
    final name = await prefs.getString('username');

    if (!mounted) return;

    setState(() {
      savedName = name ?? '';
    });
  }

  Future<void> saveName() async {
    await prefs.setString('username', controller.text);

    await loadName();
  }

  Future<void> deleteName() async {
    await prefs.remove('username');

    controller.clear();
    await loadName();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('SharedPreferences'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Введите имя',
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: saveName,
              child: const Text('Сохранить'),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: deleteName,
              child: const Text('Удалить'),
            ),

            const SizedBox(height: 30),

            Text(
              'Сохранённое имя: $savedName',
              style: const TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}