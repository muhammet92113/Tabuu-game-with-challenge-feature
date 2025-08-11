import 'dart:math';
import 'package:flutter/material.dart';
import '../data/word_pool.dart';

class SingleModeScreen extends StatefulWidget {
  final List<String> players; // Örnek: ["Oyuncu 1: Hamide", "Oyuncu 2: Mehmet"]

  const SingleModeScreen({super.key, required this.players});

  @override
  _SingleModeScreenState createState() => _SingleModeScreenState();
}

class _SingleModeScreenState extends State<SingleModeScreen> {
  late List<Map<String, dynamic>> _kalanKelimeler;
  Map<String, dynamic>? _guncelKelime;

  Map<String, int> scores = {};

  @override
  void initState() {
    super.initState();
    _kalanKelimeler = List.from(WordPool.words);

    // Her oyuncu için skor 0
    for (var name in widget.players) {
      scores[name] = 0;
    }

    _rastgeleKelimeSec();
  }

  void _rastgeleKelimeSec() {
    if (_kalanKelimeler.isNotEmpty) {
      final randomIndex = Random().nextInt(_kalanKelimeler.length);
      setState(() {
        _guncelKelime = _kalanKelimeler.removeAt(randomIndex);
      });
    } else {
      setState(() {
        _guncelKelime = null;
      });
    }
  }

  // +1 verince kelime otomatik geç
  void _increaseScore(String player) {
    setState(() {
      scores[player] = (scores[player] ?? 0) + 1;
    });
    _rastgeleKelimeSec();
  }

  // Elle kelime geç
  void _skipWord() {
    _rastgeleKelimeSec();
  }

  @override
  Widget build(BuildContext context) {
    final anaKelime = _guncelKelime?['kelime'] ?? 'Bitti!';
    final tabuListesi = _guncelKelime?['yasakli'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tek Anlatıcı Mod (Süresiz)'),
      ),
      body: _guncelKelime == null
          ? const Center(
        child: Text(
          "Tüm kelimeler kullanıldı!",
          style: TextStyle(fontSize: 24),
        ),
      )
          : SingleChildScrollView(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              // Ortalamak için:
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text(
                  anaKelime,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                ...tabuListesi.map((tabu) => Text('- $tabu', textAlign: TextAlign.center)),
                const SizedBox(height: 20),

                ElevatedButton(
                  onPressed: _skipWord,
                  child: const Text('Kelime Geç'),
                ),
                const SizedBox(height: 30),

                if (widget.players.isEmpty)
                  const Text('Oyuncu eklenmedi.', textAlign: TextAlign.center),
                if (widget.players.isNotEmpty)
                  Wrap(
                    spacing: 20,
                    runSpacing: 20,
                    alignment: WrapAlignment.center,
                    children: widget.players.map((player) {
                      final score = scores[player] ?? 0;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              player,
                              textAlign: TextAlign.center,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          const SizedBox(height: 5),
                          ElevatedButton(
                            onPressed: () => _increaseScore(player),
                            child: Text('+1 (Skor: $score)'),
                          ),
                        ],
                      );
                    }).toList(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
