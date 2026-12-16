import 'package:flutter/material.dart';

class ImagesPage extends StatelessWidget {
  const ImagesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Изображения'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Картинка из интернета',
            style: TextStyle(fontSize: 20),
          ),

          const SizedBox(height: 15),

          Image.network(
            'https://picsum.photos/id/237/400/250',
            height: 200,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return const Text('Не удалось загрузить картинку');
            },
          ),

          const SizedBox(height: 30),

          const Text(
            'Картинка из проекта',
            style: TextStyle(fontSize: 20),
          ),

          const SizedBox(height: 15),

          Image.asset(
            'assets/photo.png',
            height: 200,
            fit: BoxFit.contain,
          ),
        ],
      ),
    );
  }
}