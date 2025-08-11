import 'package:flutter/material.dart';
import 'single_mode_screen.dart';

class SingleModeSetupScreen extends StatefulWidget {
  const SingleModeSetupScreen({super.key});

  @override
  _SingleModeSetupScreenState createState() => _SingleModeSetupScreenState();
}

class _SingleModeSetupScreenState extends State<SingleModeSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  List<String> players = [];

  void _addPlayer() {
    final rawName = _nameController.text.trim();
    if (rawName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İsim boş olamaz!')),
      );
      return;
    }
    if (players.length >= 10) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('En fazla 10 kişi ekleyebilirsiniz.')),
      );
      return;
    }
    // Yeni eklenecek oyuncu ismi
    final index = players.length + 1; // Oyuncu numarası
    final displayName = 'Oyuncu $index: $rawName';

    setState(() {
      players.add(displayName);
    });
    _nameController.clear();
  }

  void _startGame() {
    if (players.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen en az 1 kişi ekleyin.')),
      );
      return;
    }
    // Oyun ekranına geç, players listesini parametre olarak gönder
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SingleModeScreen(players: players),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tek Anlatıcı - Oyuncu Ekle'),
      ),
      body: Center( // Tüm ekranı ortalamak
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            // Ortalamak için:
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const Text(
                'Maksimum 10 kişi ekleyebilirsiniz.',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // İsim girişi
                  Expanded(
                    child: TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Oyuncu ismi'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _addPlayer,
                    child: const Text('Ekle'),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Eklenen isimleri ortalamak için Wrap veya Column
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: players.map((p) => Container(
                  padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade100,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(p),
                )).toList(),
              ),

              const SizedBox(height: 30),
              ElevatedButton(
                onPressed: _startGame,
                child: const Text('BAŞLAT'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
