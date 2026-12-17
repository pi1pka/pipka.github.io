import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;

class FirestorePage extends StatefulWidget {
  const FirestorePage({super.key});

  @override
  State<FirestorePage> createState() => _FirestorePageState();
}

class _FirestorePageState extends State<FirestorePage> {
  final controller = TextEditingController();

  Uint8List? selectedImage;
  bool loading = false;

  Future<void> chooseImage() async {
    try {
      final file = await ImagePicker().pickImage(
        source: ImageSource.gallery,
      );

      if (file == null) return;

      final bytes = await file.readAsBytes();
      final photo = img.decodeImage(bytes);

      if (photo == null) {
        throw Exception('Не удалось открыть изображение');
      }

      // Уменьшаем картинку перед сохранением
      final resized = photo.width > 600
          ? img.copyResize(photo, width: 600)
          : photo;

      final compressed = Uint8List.fromList(
        img.encodeJpg(resized, quality: 65),
      );

      if (compressed.length > 500000) {
        throw Exception('Изображение слишком большое');
      }

      setState(() {
        selectedImage = compressed;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    }
  }

  Future<void> saveNote() async {
    final text = controller.text.trim();

    if (text.isEmpty && selectedImage == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    setState(() => loading = true);

    try {
      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('notes')
          .add({
        'text': text,
        'image': selectedImage == null
            ? ''
            : base64Encode(selectedImage!),
        'date': FieldValue.serverTimestamp(),
      });

      controller.clear();

      if (!mounted) return;

      setState(() {
        selectedImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Сохранено!')),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ошибка: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Firestore')),
        body: const Center(
          child: Text('Сначала войдите через Firebase'),
        ),
      );
    }

    final notes = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('notes');

    return Scaffold(
      appBar: AppBar(title: const Text('Firestore')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'Введите текст',
              ),
            ),

            const SizedBox(height: 10),

            ElevatedButton.icon(
              onPressed: loading ? null : chooseImage,
              icon: const Icon(Icons.image),
              label: const Text('Выбрать изображение'),
            ),

            if (selectedImage != null) ...[
              const SizedBox(height: 10),

              Image.memory(
                selectedImage!,
                height: 130,
              ),

              TextButton(
                onPressed: () {
                  setState(() => selectedImage = null);
                },
                child: const Text('Убрать изображение'),
              ),
            ],

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: loading ? null : saveNote,
              child: Text(
                loading ? 'Сохранение...' : 'Сохранить',
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: notes.snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return Text('Ошибка: ${snapshot.error}');
                  }

                  if (!snapshot.hasData) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  final documents = snapshot.data!.docs;

                  if (documents.isEmpty) {
                    return const Center(
                      child: Text('Записей пока нет'),
                    );
                  }

                  return ListView.builder(
                    itemCount: documents.length,
                    itemBuilder: (context, index) {
                      final note = documents[index];

                      final data =
                          note.data() as Map<String, dynamic>;

                      final text = data['text'] ?? '';
                      final image = data['image'] ?? '';

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(text.toString()),
                                  ),

                                  IconButton(
                                    onPressed: () async {
                                      await note.reference.delete();
                                    },
                                    icon: const Icon(Icons.delete),
                                  ),
                                ],
                              ),

                              if (image is String &&
                                  image.isNotEmpty)
                                Image.memory(
                                  base64Decode(image),
                                  height: 180,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}