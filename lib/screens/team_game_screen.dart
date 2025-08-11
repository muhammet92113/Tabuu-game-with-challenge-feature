import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../data/word_pool.dart';

enum TeamGameView { playing, waiting }

class TeamGameScreen extends StatefulWidget {
  final String team1;
  final String team2;
  final int puanKesintisi;
  final int hedefSkor;
  final int turnTime; // Her turun süresi (sn)
  final int challengeCount; // Tur başına challenge sayısı

  const TeamGameScreen({
    super.key,
    required this.team1,
    required this.team2,
    required this.puanKesintisi,
    required this.hedefSkor,
    required this.turnTime,
    required this.challengeCount,
  });

  @override
  _TeamGameScreenState createState() => _TeamGameScreenState();
}

class _TeamGameScreenState extends State<TeamGameScreen> {
  late List<Map<String, dynamic>> _kalanKelimeler;
  Map<String, dynamic>? _guncelKelime;

  int _skorTeam1 = 0;
  int _skorTeam2 = 0;

  int _turnTeam1 = 0; // Takım 1 kaç tur oynadı
  int _turnTeam2 = 0; // Takım 2 kaç tur oynadı
  bool _team1Active = true; // Hangi takımın sırası

  bool _sonSans = false; // "Son Şans" hakkı verildi mi?

  // Tur süresiyle ilgili
  int _timeLeft = 0;
  Timer? _timer;

  // Oyun ekranı mı, yoksa bekleme (dinlenme) ekranı mı?
  TeamGameView _currentView = TeamGameView.playing;

  // Challenge ile ilgili değişkenler
  int _challengeCountTeam1 = 0; // Takım 1'in bu turda kullandığı challenge sayısı
  int _challengeCountTeam2 = 0; // Takım 2'nin bu turda kullandığı challenge sayısı
  bool _isChallengeActive = false; // Challenge aktif mi?
  bool _challengeLocked = false; // Challenge kilitli mi? (3 kelime üst üste pas/tabu)
  int _consecutivePassTabu = 0; // Üst üste pas/tabu sayısı
  String? _challengingTeam; // Hangi takım challenge yapıyor

  @override
  void initState() {
    super.initState();
    // Varsayılan olarak, WordPool'daki kelimeleri al
    _kalanKelimeler = List.from(WordPool.words);
    _rastgeleKelimeSec();

    // İlk tur ayarları
    _timeLeft = widget.turnTime;
    _startTimer();
  }

  // ==================== TIMER VE TUR BİTİMİ ====================

  void _startTimer() {
    _timer?.cancel(); // herhangi bir önceki timer'ı iptal
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_timeLeft > 0) {
        setState(() {
          _timeLeft--;
        });
      } else {
        // Süre bitti => turn ends
        t.cancel();
        _endTurn();
      }
    });
  }

  void _endTurn() {
    // Mevcut turu bitirirken, oynayan takımın tur sayısını artır
    if (_team1Active) {
      _turnTeam1++;
    } else {
      _turnTeam2++;
    }

    // Challenge sayılarını sıfırla
    _challengeCountTeam1 = 0;
    _challengeCountTeam2 = 0;
    _isChallengeActive = false;
    _challengingTeam = null;
    _challengeLocked = false;
    _consecutivePassTabu = 0;

    // Hedef Skor / Son Şans kontrolü
    _kontrolHedef();

    // Sırayı hemen değiştirelim ki bekleme ekranında "Bir sonraki tur" doğru gösterilsin
    setState(() {
      _team1Active = !_team1Active;
      _currentView = TeamGameView.waiting;
    });
  }

  void _startNextTurn() {
    // Bekleme ekranından tekrar “oyuna” dön
    // Artık _team1Active zaten bir sonraki takımı gösteriyor
    setState(() {
      _timeLeft = widget.turnTime;
      _currentView = TeamGameView.playing;
    });

    _startTimer();
  }

  // ==================== KELİME GEÇİŞ ====================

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

  // ==================== BUTONLAR ====================

  // TABU => -puanKesintisi
  void _tabu() {
    if (_guncelKelime == null) return;
    
    // Üst üste pas/tabu sayısını artır
    _consecutivePassTabu++;
    
    // 3 kelime üst üste pas/tabu yapıldıysa challenge'ı kilitle
    if (_consecutivePassTabu >= 3) {
      _challengeLocked = true;
    }
    
    setState(() {
      if (_team1Active) {
        _skorTeam1 -= widget.puanKesintisi;
      } else {
        _skorTeam2 -= widget.puanKesintisi;
      }
    });
    _rastgeleKelimeSec();
  }

  // DOĞRU => +1
  void _dogru() {
    if (_guncelKelime == null) return;
    
    // Üst üste pas/tabu sayısını sıfırla
    _consecutivePassTabu = 0;
    _challengeLocked = false;
    
    setState(() {
      if (_team1Active) {
        _skorTeam1++;
      } else {
        _skorTeam2++;
      }
    });
    _rastgeleKelimeSec();
  }

  // PAS => Cezasız kelime geç
  void _pas() {
    if (_guncelKelime == null) return;
    
    // Üst üste pas/tabu sayısını artır
    _consecutivePassTabu++;
    
    // 3 kelime üst üste pas/tabu yapıldıysa challenge'ı kilitle
    if (_consecutivePassTabu >= 3) {
      _challengeLocked = true;
    }
    
    _rastgeleKelimeSec();
  }

  // CHALLENGE => Challenge başlat
  void _challenge() {
    if (_guncelKelime == null || _challengeLocked) return;
    
    // Hangi takımın challenge hakkı var kontrol et
    int currentTeamChallengeCount = _team1Active ? _challengeCountTeam1 : _challengeCountTeam2;
    if (currentTeamChallengeCount >= widget.challengeCount) return;
    
    setState(() {
      _isChallengeActive = true;
      _challengingTeam = _team1Active ? widget.team1 : widget.team2;
      if (_team1Active) {
        _challengeCountTeam1++;
      } else {
        _challengeCountTeam2++;
      }
    });
  }

  // CHALLENGE DOĞRU => Challenge'da doğru cevap
  void _challengeDogru() {
    if (!_isChallengeActive || _guncelKelime == null) return;
    
    setState(() {
      // Challenge yapan takım puan alır
      if (_challengingTeam == widget.team1) {
        _skorTeam1++;
      } else {
        _skorTeam2++;
      }
      _isChallengeActive = false;
      _challengingTeam = null;
    });
    _rastgeleKelimeSec();
  }

  // CHALLENGE YANLIŞ => Challenge'da yanlış cevap
  void _challengeYanlis() {
    if (!_isChallengeActive || _guncelKelime == null) return;
    
    setState(() {
      // Challenge yapmayan takım puan alır
      if (_challengingTeam == widget.team1) {
        _skorTeam2++;
      } else {
        _skorTeam1++;
      }
      _isChallengeActive = false;
      _challengingTeam = null;
    });
    _rastgeleKelimeSec();
  }

  // TURU BİTİR => Bu turu hemen bitir
  void _turuBitir() {
    _timer?.cancel();
    _endTurn();
  }

  // ==================== HEDEF KONTROL, SON ŞANS ====================

  void _kontrolHedef() {
    if (_skorTeam1 >= widget.hedefSkor || _skorTeam2 >= widget.hedefSkor) {
      if (_skorTeam1 > _skorTeam2) {
        if (_turnTeam1 == _turnTeam2) {
          _showKazanan(widget.team1);
        } else {
          if (!_sonSans) {
            _sonSans = true;
            _showSonSans(widget.team2);
          }
        }
      } else if (_skorTeam2 > _skorTeam1) {
        if (_turnTeam1 == _turnTeam2) {
          _showKazanan(widget.team2);
        } else {
          if (!_sonSans) {
            _sonSans = true;
            _showSonSans(widget.team1);
          }
        }
      } else {
        // Eşit skor
        if (_turnTeam1 == _turnTeam2) {
          _showUzatma();
        } else {
          if (!_sonSans) {
            _sonSans = true;
            if (_turnTeam1 > _turnTeam2) {
              _showSonSans(widget.team2);
            } else {
              _showSonSans(widget.team1);
            }
          }
        }
      }
    }
  }

  void _showSonSans(String team) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Son Şans!"),
        content: Text("$team bir tur daha oynayacak. Skor avantajını yakalarsa sonucu değiştirebilir."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Tamam"),
          )
        ],
      ),
    );
  }

  void _showKazanan(String kazananTeam) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Oyun Bitti"),
        content: Text(
            "$kazananTeam Kazandı!\n\n${widget.team1}: $_skorTeam1 - ${widget.team2}: $_skorTeam2"),
        actions: [
          TextButton(
            child: const Text("Kapat"),
            onPressed: () {
              Navigator.pop(context); // alert
              Navigator.pop(context); // game screen
            },
          )
        ],
      ),
    );
  }

  void _showUzatma() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Uzatma!"),
        content: const Text("Skorlar eşit ve tur sayıları eşit. Uzatma turu yapabilirsiniz."),
        actions: [
          TextButton(
            child: const Text("Tamam"),
            onPressed: () => Navigator.pop(context),
          )
        ],
      ),
    );
  }

  // ==================== BUILD ====================

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Eğer bekleme ekranındaysak
    if (_currentView == TeamGameView.waiting) {
      return Scaffold(
        appBar: AppBar(
          title: Text('${widget.team1} vs ${widget.team2} - Bekleme Ekranı'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text("${widget.team1} Skor: $_skorTeam1", style: const TextStyle(fontSize: 18)),
              Text("${widget.team2} Skor: $_skorTeam2", style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 20),
              // Artık sıra _team1Active'ı TERS çevirdik, yani gerçekte next team
              Text(
                "Bir sonraki tur: ${_team1Active ? widget.team1 : widget.team2}",
                style: const TextStyle(fontSize: 20),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _startNextTurn,
                child: const Text("Sonraki Tura Başla"),
              ),
            ],
          ),
        ),
      );
    }

    // Oyun Ekranı
    final anaKelime = _guncelKelime?['kelime'] ?? 'Bitti!';
    final tabuListesi = _guncelKelime?['yasakli'] ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.team1} vs ${widget.team2} (Hedef: ${widget.hedefSkor})'),
      ),
      body: Center(
        child: _guncelKelime == null
            ? const Text("Tüm kelimeler bitti!", style: TextStyle(fontSize: 24))
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Skorlar
            Text("${widget.team1} Skor: $_skorTeam1", style: const TextStyle(fontSize: 18)),
            Text("${widget.team2} Skor: $_skorTeam2", style: const TextStyle(fontSize: 18)),
            const SizedBox(height: 10),

            // Challenge durumu
            if (widget.challengeCount > 0) ...[
              Text(
                "Challenge: ${_team1Active ? widget.team1 : widget.team2} - ${_team1Active ? _challengeCountTeam1 : _challengeCountTeam2}/${widget.challengeCount}",
                style: const TextStyle(fontSize: 14, color: Colors.orange),
              ),
              if (_challengeLocked)
                const Text(
                  "Challenge Kilitli! (3 kelime üst üste pas/tabu)",
                  style: TextStyle(fontSize: 12, color: Colors.red),
                ),
              const SizedBox(height: 10),
            ],

            // Süre
            Text("Süre: $_timeLeft", style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 10),

            // Sıra
            Text(
              "Sıra: ${_team1Active ? widget.team1 : widget.team2}",
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),

            // Challenge aktifse farklı UI göster
            if (_isChallengeActive) ...[
              Text(
                "CHALLENGE!",
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.red),
              ),
              Text(
                "$_challengingTeam kelimeyi biliyor mu?",
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 20),
              
              // Ana kelime (challenge'da gizli)
              Text(
                "???",
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              // Challenge butonları
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _challengeDogru,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                    child: const Text("BİLİYOR", style: TextStyle(color: Colors.white)),
                  ),
                  const SizedBox(width: 20),
                  ElevatedButton(
                    onPressed: _challengeYanlis,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    child: const Text("BİLMİYOR", style: TextStyle(color: Colors.white)),
                  ),
                ],
              ),
            ] else ...[
              // Normal oyun UI
              // Ana kelime
              Text(
                anaKelime,
                style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),

              // Yasaklı kelimeler
              ...List.generate(tabuListesi.length, (index) {
                return Text('- ${tabuListesi[index]}');
              }),
              const SizedBox(height: 20),

              // Butonlar: TABU, DOĞRU, PAS, CHALLENGE
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton(
                    onPressed: _tabu,
                    child: const Text("TABU"),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _dogru,
                    child: const Text("DOĞRU"),
                  ),
                  const SizedBox(width: 10),
                  ElevatedButton(
                    onPressed: _pas,
                    child: const Text("PAS"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              
              // Challenge butonu (sadece challenge sayısı > 0 ise göster)
              if (widget.challengeCount > 0) ...[
                ElevatedButton(
                  onPressed: _challengeLocked ? null : _challenge,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _challengeLocked ? Colors.grey : Colors.orange,
                  ),
                  child: Text(
                    _challengeLocked ? "CHALLENGE KİLİTLİ" : "CHALLENGE",
                    style: TextStyle(
                      color: _challengeLocked ? Colors.white70 : Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
              ],
            ],
            
            ElevatedButton(
              onPressed: _turuBitir,
              child: const Text("TURU BİTİR"),
            ),
          ],
        ),
      ),
    );
  }
}
