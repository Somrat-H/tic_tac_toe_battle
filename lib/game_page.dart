import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class GamePage extends StatefulWidget {
  final bool isSinglePlayer;
  const GamePage({super.key, required this.isSinglePlayer});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  List<String> board = List.filled(9, '');
  bool isXTurn = true;
  String winner = '';
  List<int>? winningLine; // Stores the winning pattern [0,1,2] etc.

  BannerAd? _bannerAd;
  InterstitialAd? _interstitialAd;

  @override
  void initState() {
    super.initState();
    loadAds();
  }

  void loadAds() {
    _bannerAd = BannerAd(
      size: AdSize.banner,
      adUnitId: "ca-app-pub-6874893790833227~9740170556", // Test ID
      listener: const BannerAdListener(),
      request: const AdRequest(),
    )..load();

    InterstitialAd.load(
      adUnitId: "ca-app-pub-6874893790833227~9740170556", // Test ID
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitialAd = ad,
        onAdFailedToLoad: (error) => _interstitialAd = null,
      ),
    );
  }

  void handleTap(int index) {
    if (board[index] != '' || winner != '') return;
    setState(() {
      board[index] = 'X';
      isXTurn = false;
      checkWinner();
    });

    if (widget.isSinglePlayer && winner == '') {
      Future.delayed(const Duration(milliseconds: 600), computerMove);
    }
  }

  void computerMove() {
    List<int> empty = List.generate(9, (i) => i).where((i) => board[i] == '').toList();
    if (empty.isEmpty || winner != '') return;
    int move = empty[Random().nextInt(empty.length)];
    setState(() {
      board[move] = 'O';
      isXTurn = true;
      checkWinner();
    });
  }

  void checkWinner() {
    List<List<int>> patterns = [
      [0,1,2],[3,4,5],[6,7,8], // Rows
      [0,3,6],[1,4,7],[2,5,8], // Cols
      [0,4,8],[2,4,6]             // Diagonals
    ];

    for (var p in patterns) {
      if (board[p[0]] != '' && board[p[0]] == board[p[1]] && board[p[0]] == board[p[2]]) {
        setState(() {
          winner = board[p[0]];
          winningLine = p;
        });
        _interstitialAd?.show();
        return;
      }
    }
    if (!board.contains('') && winner == '') setState(() => winner = 'Draw');
  }

  void resetGame() {
    setState(() {
      board = List.filled(9, '');
      isXTurn = true;
      winner = '';
      winningLine = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF006D74),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text("GAME BOARD", style: GoogleFonts.bangers(letterSpacing: 2)),
        centerTitle: true,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          _buildStatusDisplay(),
          const Spacer(),
          
          // --- THE STYLIZED GAME BOARD ---
          Center(
            child: Container(
              width: 320,
              height: 320,
              decoration: BoxDecoration(
                color: const Color(0xFF004D40),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: Colors.white24, width: 4),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.4), blurRadius: 20, offset: const Offset(0, 10))],
              ),
              child: Stack(
                children: [
                  _buildGridLines(),
                  GridView.builder(
                    padding: const EdgeInsets.all(10),
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3),
                    itemCount: 9,
                    itemBuilder: (context, i) => GestureDetector(
                      onTap: () => handleTap(i),
                      child: Container(
                        color: Colors.transparent,
                        child: Center(child: _buildXO(board[i])),
                      ),
                    ),
                  ),
                  if (winningLine != null) CustomPaint(size: const Size(300, 300), painter: WinningStrikePainter(winningLine!)),
                ],
              ),
            ),
          ),
          
          const Spacer(),
          _buildRestartBtn(),
          const SizedBox(height: 20),
          if (_bannerAd != null) SizedBox(height: 50, child: AdWidget(ad: _bannerAd!)),
        ],
      ),
    );
  }

  Widget _buildStatusDisplay() {
    String msg = winner == '' ? (isXTurn ? "YOUR TURN" : "AI THINKING...") : (winner == 'Draw' ? "DRAW!" : "$winner WINS!");
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 10),
      decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(20)),
      child: Text(msg, style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
    );
  }

  Widget _buildXO(String type) {
    if (type == 'X') {
      return Icon(Icons.close_rounded, size: 75, color: Colors.orangeAccent, shadows: [Shadow(color: Colors.black45, blurRadius: 10, offset: Offset(2, 4))]);
    } else if (type == 'O') {
      return Icon(Icons.circle_outlined, size: 60, color: const Color(0xFFC6FF00), shadows: [Shadow(color: Colors.black45, blurRadius: 10, offset: Offset(2, 4))]);
    }
    return const SizedBox();
  }

  Widget _buildGridLines() {
    return CustomPaint(
      size: const Size(320, 320),
      painter: BoardGridPainter(),
    );
  }

  Widget _buildRestartBtn() {
    return ElevatedButton(
      onPressed: resetGame,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.yellowAccent,
        padding: const EdgeInsets.symmetric(horizontal: 50, vertical: 15),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: const Text("RESTART", style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16)),
    );
  }
}

// --- PAINTERS ---

class BoardGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    var p = Paint()..color = Colors.white12..strokeWidth = 6..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(size.width/3, 20), Offset(size.width/3, size.height-20), p);
    canvas.drawLine(Offset(2*size.width/3, 20), Offset(2*size.width/3, size.height-20), p);
    canvas.drawLine(Offset(20, size.height/3), Offset(size.width-20, size.height/3), p);
    canvas.drawLine(Offset(20, 2*size.height/3), Offset(size.width-20, 2*size.height/3), p);
  }
  @override bool shouldRepaint(CustomPainter old) => false;
}

class WinningStrikePainter extends CustomPainter {
  final List<int> line;
  WinningStrikePainter(this.line);
  @override
  void paint(Canvas canvas, Size size) {
    var p = Paint()..color = Colors.yellowAccent..strokeWidth = 12..strokeCap = StrokeCap.round..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    Offset s = _getPos(line[0], size);
    Offset e = _getPos(line[2], size);
    canvas.drawLine(s, e, p);
    canvas.drawLine(s, e, Paint()..color = Colors.white..strokeWidth = 4..strokeCap = StrokeCap.round);
  }
  Offset _getPos(int i, Size s) => Offset((i % 3) * (s.width / 3) + (s.width / 6), (i ~/ 3) * (s.height / 3) + (s.height / 6));
  @override bool shouldRepaint(CustomPainter old) => true;
}