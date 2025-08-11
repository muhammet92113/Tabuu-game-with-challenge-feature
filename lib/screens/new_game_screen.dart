import 'package:flutter/material.dart';
import 'single_mode_setup_screen.dart';
import 'single_mode_screen.dart';
import 'team_mode_screen.dart';

class NewGameScreen extends StatelessWidget {
  final int challengeCount;
  
  const NewGameScreen({
    super.key,
    required this.challengeCount,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Yeni Oyun'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Tek Anlatıcı Modu
            ElevatedButton(
              child: const Text('Tek Anlatıcı Modu'),
              onPressed: () {
                // İki seçenekli alt menü:
                showModalBottomSheet(
                  context: context,
                  builder: (ctx) {
                    return Container(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Tek Anlatıcı Seçenekleri',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          ElevatedButton(
                            onPressed: () {
                              // Oyuncu ismi ekleme ekranına git
                              Navigator.pop(ctx); // sheet kapansın
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SingleModeSetupScreen(),
                                ),
                              );
                            },
                            child: const Text('Oyuncu Sayısı Belirle'),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton(
                            onPressed: () {
                              // Direkt başlasın, players = []
                              Navigator.pop(ctx);
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SingleModeScreen(players: []),
                                ),
                              );
                            },
                            child: const Text('Hemen Başlasın'),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
            const SizedBox(height: 20),

            // Takımlı Mod
            ElevatedButton(
              child: const Text('Takımlı Mod'),
              onPressed: () {
                // Basıldığında team_mode_screen.dart'e gitmesi gerekiyor
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => TeamModeScreen(
                      challengeCount: challengeCount,
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
