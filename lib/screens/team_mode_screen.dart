import 'package:flutter/material.dart';
import 'team_game_screen.dart';

class TeamModeScreen extends StatefulWidget {
  final int challengeCount;
  
  const TeamModeScreen({
    super.key,
    required this.challengeCount,
  });

  @override
  _TeamModeScreenState createState() => _TeamModeScreenState();
}

class _TeamModeScreenState extends State<TeamModeScreen> {
  final TextEditingController _team1Controller = TextEditingController();
  final TextEditingController _team2Controller = TextEditingController();

  int _puanKesintisi = 1;
  double _hedef = 25;   // Hedef Skor (varsayılan)
  double _turnTime = 60; // Tur süresi (varsayılan 60 sn)

  void _startGame() {
    final team1Name = _team1Controller.text.isEmpty ? "Takım 1" : _team1Controller.text;
    final team2Name = _team2Controller.text.isEmpty ? "Takım 2" : _team2Controller.text;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => TeamGameScreen(
          team1: team1Name,
          team2: team2Name,
          puanKesintisi: _puanKesintisi,
          hedefSkor: _hedef.toInt(),
          turnTime: _turnTime.toInt(),
          challengeCount: widget.challengeCount,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Takımlı Mod Ayarları'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _team1Controller,
              decoration: const InputDecoration(labelText: '1. Takım Adı'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _team2Controller,
              decoration: const InputDecoration(labelText: '2. Takım Adı'),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Tabu Puan Kesintisi:'),
                DropdownButton<int>(
                  value: _puanKesintisi,
                  items: [1, 2, 3, 4, 5].map((e) {
                    return DropdownMenuItem(value: e, child: Text('$e'));
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _puanKesintisi = val ?? 1;
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Hedef Skor: ${_hedef.toInt()}'),
            Slider(
              value: _hedef,
              min: 5,
              max: 50,
              divisions: 45,
              label: '${_hedef.toInt()}',
              onChanged: (val) {
                setState(() {
                  _hedef = val;
                });
              },
            ),
            const SizedBox(height: 12),
            Text('Tur Süresi (sn): ${_turnTime.toInt()}'),
            Slider(
              value: _turnTime,
              min: 10,
              max: 180,
              divisions: 17,
              label: '${_turnTime.toInt()}',
              onChanged: (val) {
                setState(() {
                  _turnTime = val;
                });
              },
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _startGame,
              child: const Text('Oyunu Başlat'),
            ),
          ],
        ),
      ),
    );
  }
}
