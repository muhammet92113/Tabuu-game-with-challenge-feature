import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/word_pool.dart';

class GameScreen extends StatefulWidget {
  final String team1;
  final String team2;
  final int puanKesintisi;
  final int sure;

  const GameScreen({
    super.key,
    required this.team1,
    required this.team2,
    required this.puanKesintisi,
    required this.sure,
  });

  @override
  _GameScreenState createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  late List<Map<String, dynamic>> _kalanKelimeler;
  Map<String, dynamic>? _guncelKelime;
  late int _sure;
  Timer? _timer;

  int _skorTeam1 = 0;
  int _skorTeam2 = 0;
  bool _team1Active = true;

  @override
  void initState() {
    super.initState();
    // Tüm kelimeleri kopyala
    _kalanKelimeler = List.from(WordPool.words);
    _rastgeleKelimeSec();
    _sure = widget.sure;
    _sureyiBaslat();
  }

  void _sureyiBaslat() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_sure > 0) {
        setState(() {
          _sure--;
        });
      } else {
        timer.cancel();
        // Süre doldu
      }
    });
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

  void _kelimeBildi() {
    setState(() {
      if (_team1Active) {
        _skorTeam1++;
      } else {
        _skorTeam2++;
      }
    });
    _rastgeleKelimeSec();
  }

  void _tabuKelimesiSoylendi() {
    setState(() {
      if (_team1Active) {
        _skorTeam1 -= widget.puanKesintisi;
      } else {
        _skorTeam2 -= widget.puanKesintisi;
      }
    });
    _rastgeleKelimeSec();
  }

  void _takimDegistir() {
    setState(() {
      _team1Active = !_team1Active;
      _timer?.cancel();
      _sure = widget.sure; // yeni turda süreyi sıfırla
    });
    _sureyiBaslat();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final anaKelime = _guncelKelime?['kelime'] ?? 'Bitti!';
    final tabuListesi = _guncelKelime?['yasakli'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.team1} vs ${widget.team2}'),
      ),
      body: Center(
        child: _guncelKelime == null
            ? const Text(
          "Tüm kelimeler bitti!",
          style: TextStyle(fontSize: 24),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text('Süre: $_sure', style: const TextStyle(fontSize: 24)),
            const SizedBox(height: 10),
            Text(
              'Oynayan takım: ${_team1Active ? widget.team1 : widget.team2}',
              style: const TextStyle(fontSize: 20),
            ),
            const SizedBox(height: 20),
            Text(
              anaKelime,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            ...List.generate(tabuListesi.length, (i) {
              return Text('- ${tabuListesi[i]}');
            }),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _kelimeBildi,
              child: const Text('Bildi (+1)'),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _tabuKelimesiSoylendi,
              child: Text('Tabu Kelimesi (-${widget.puanKesintisi})'),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _takimDegistir,
              child: const Text('Takım Değiştir'),
            ),
            const SizedBox(height: 20),
            Text('${widget.team1} Skor: $_skorTeam1', style: const TextStyle(fontSize: 18)),
            Text('${widget.team2} Skor: $_skorTeam2', style: const TextStyle(fontSize: 18)),
          ],
        ),
      ),
    );
  }
}
