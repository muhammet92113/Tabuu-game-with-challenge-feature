import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'screens/new_game_screen.dart';
import 'screens/add_word_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(const TabuOyunuApp());
}

class TabuOyunuApp extends StatefulWidget {
  const TabuOyunuApp({super.key});

  @override
  _TabuOyunuAppState createState() => _TabuOyunuAppState();
}

class _TabuOyunuAppState extends State<TabuOyunuApp> {
  final AudioPlayer _player = AudioPlayer();
  bool _muzikAcik = true;
  double _sesSeviyesi = 0.5; // Varsayılan %50 ses
  int _challengeCount = 2; // Varsayılan tur başına 2 challenge

  @override
  void initState() {
    super.initState();
    _initMusic();
  }

  // İlk açılışta müzik başlasın
  Future<void> _initMusic() async {
    await _player.setReleaseMode(ReleaseMode.loop);
    await _player.setVolume(_sesSeviyesi);
    await _player.play(AssetSource('sounds/background.mp3'));
  }

  Future<void> _playMusic() async {
    await _player.resume();
  }

  Future<void> _pauseMusic() async {
    await _player.pause();
  }

  Future<void> _setVolume(double volume) async {
    await _player.setVolume(volume);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Tabu Oyunu',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Tabu Oyunu'),
          actions: [
            IconButton(
              icon: Icon(_muzikAcik ? Icons.music_note : Icons.music_off),
              onPressed: () {
                setState(() {
                  _muzikAcik = !_muzikAcik;
                  if (_muzikAcik) {
                    _playMusic();
                  } else {
                    _pauseMusic();
                  }
                });
              },
            ),
          ],
        ),
        body: GirisEkrani(
          muzikAcik: _muzikAcik,
          sesSeviyesi: _sesSeviyesi,
          onVolumeChange: (yeniSes) {
            setState(() {
              _sesSeviyesi = yeniSes;
            });
            _setVolume(yeniSes);
          },
          challengeCount: _challengeCount,
        ),
      ),
    );
  }
}

class GirisEkrani extends StatelessWidget {
  final bool muzikAcik;
  final double sesSeviyesi;
  final Function(double) onVolumeChange;
  final int challengeCount;

  const GirisEkrani({
    super.key,
    required this.muzikAcik,
    required this.sesSeviyesi,
    required this.onVolumeChange,
    required this.challengeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ElevatedButton(
            child: const Text('Yeni Oyun'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => NewGameScreen(
                  challengeCount: challengeCount,
                )),
              );
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            child: const Text('Kelime Ekle'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddWordScreen()),
              );
            },
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            child: const Text('Ayarlar'),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsScreen(
                    muzikAcik: muzikAcik,
                    sesSeviyesi: sesSeviyesi,
                    onVolumeChange: (yeniSes) {
                      setState(() {
                        _sesSeviyesi = yeniSes;
                      });
                      _setVolume(yeniSes);
                    },
                    challengeCount: _challengeCount,
                    onChallengeCountChange: (yeniChallengeCount) {
                      setState(() {
                        _challengeCount = yeniChallengeCount;
                      });
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
