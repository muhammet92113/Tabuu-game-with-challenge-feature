import 'package:flutter/material.dart';
import '../data/word_pool.dart';

class AddWordScreen extends StatefulWidget {
  const AddWordScreen({super.key});

  @override
  _AddWordScreenState createState() => _AddWordScreenState();
}

class _AddWordScreenState extends State<AddWordScreen> {
  final TextEditingController _mainWordController = TextEditingController();
  final List<TextEditingController> _tabuControllers = List.generate(5, (_) => TextEditingController());

  void _addWord() {
    final mainWord = _mainWordController.text.trim();
    final tabooWords = _tabuControllers
        .map((c) => c.text.trim())
        .where((element) => element.isNotEmpty)
        .toList();

    if (mainWord.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ana kelime boş olamaz!')),
      );
      return;
    }

    setState(() {
      WordPool.words.add({
        'kelime': mainWord.toUpperCase(),
        'yasakli': tabooWords,
      });
    });

    // Formu temizle
    _mainWordController.clear();
    for (var c in _tabuControllers) {
      c.clear();
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Kelime eklendi!')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelime Ekle'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _mainWordController,
              decoration: const InputDecoration(labelText: "Ana Kelime"),
            ),
            const SizedBox(height: 10),
            // 5 Yasaklı Kelime
            ...List.generate(5, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: TextField(
                  controller: _tabuControllers[index],
                  decoration: InputDecoration(
                    labelText: "Yasaklı Kelime ${index + 1}",
                  ),
                ),
              );
            }),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addWord,
              child: const Text('Kelimeyi Ekle'),
            ),
          ],
        ),
      ),
    );
  }
}
