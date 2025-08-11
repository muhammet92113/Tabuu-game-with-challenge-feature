import 'package:flutter/material.dart';

class SettingsScreen extends StatefulWidget {
  final bool muzikAcik;
  final double sesSeviyesi;
  final Function(double) onVolumeChange;
  final int challengeCount;
  final Function(int) onChallengeCountChange;

  const SettingsScreen({
    super.key,
    required this.muzikAcik,
    required this.sesSeviyesi,
    required this.onVolumeChange,
    required this.challengeCount,
    required this.onChallengeCountChange,
  });

  @override
  _SettingsScreenState createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late double _localVolume;
  late int _localChallengeCount;

  @override
  void initState() {
    super.initState();
    _localVolume = widget.sesSeviyesi;
    _localChallengeCount = widget.challengeCount;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ayarlar'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text('Müzik Durumu: ${widget.muzikAcik ? "Açık" : "Kapalı"}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
            Text('Ses Seviyesi: ${(_localVolume * 100).toInt()}%'),
            Slider(
              value: _localVolume,
              min: 0.0,
              max: 1.0,
              divisions: 10,
              label: '${(_localVolume * 100).toInt()}%',
              onChanged: (val) {
                setState(() {
                  _localVolume = val;
                });
                widget.onVolumeChange(val); // Ana ekranda volume güncellenir
              },
            ),
            const SizedBox(height: 20),
            Text('Tur Başına Challenge Sayısı: $_localChallengeCount'),
            Slider(
              value: _localChallengeCount.toDouble(),
              min: 0.0,
              max: 5.0,
              divisions: 5,
              label: '$_localChallengeCount',
              onChanged: (val) {
                setState(() {
                  _localChallengeCount = val.toInt();
                });
                widget.onChallengeCountChange(_localChallengeCount);
              },
            ),
          ],
        ),
      ),
    );
  }
}
