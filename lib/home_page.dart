import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'game_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    // Colors from your image
    const Color bgDark = Color(0xFF006D74);
    const Color bgLight = Color(0xFF00BDC9);

    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [bgLight, bgDark],
          ),
        ),
        child: Stack(
          children: [
            // Background Decorative Elements (X and O)
            _buildFloatingIcon(Icons.close, 100, 40, Colors.white10),
            _buildFloatingIcon(Icons.circle_outlined, 250, null, Colors.white10, right: 30),
            _buildFloatingIcon(Icons.close, null, 60, Colors.white10, bottom: 120),

            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // --- LOGO BOARD ---
                  _buildLogoBoard(),
                  
                  const SizedBox(height: 20),

                  // --- STYLIZED TITLE ---
                  _buildGameTitle("TIC TAC TOE BATTLE"),

                  const SizedBox(height: 60),

                  // --- MULTIPLAYER BUTTON (Blue/Cyan) ---
                  _buildGlossyButton(
                    context,
                    label: "MULTIPLAYER",
                    icon: Icons.people_alt_rounded,
                    colors: [const Color(0xFF00E5FF), const Color(0xFF0081CB)],
                    isSinglePlayer: false,
                  ),

                  const SizedBox(height: 25),

                  // --- VS COMPUTER BUTTON (Green) ---
                  _buildGlossyButton(
                    context,
                    label: "VS COMPUTER",
                    icon: Icons.smart_toy_rounded,
                    colors: [const Color(0xFF76FF03), const Color(0xFF2E7D32)],
                    isSinglePlayer: true,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoBoard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFF004D40),
        borderRadius: BorderRadius.circular(25),
        border: Border.all(color: Colors.cyanAccent.withOpacity(0.5), width: 4),
        boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: const Icon(Icons.grid_3x3_rounded, size: 80, color: Colors.orangeAccent),
    );
  }

  Widget _buildGameTitle(String title) {
    return Stack(
      children: [
        // Text Outline (Stroke)
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.bangers(
            fontSize: 60,
            foreground: Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 6
              ..color = const Color(0xFF004D40),
          ),
        ),
        // Main Text
        Text(
          title,
          textAlign: TextAlign.center,
          style: GoogleFonts.bangers(
            fontSize: 60,
            color: Colors.yellowAccent,
            shadows: [
              const Shadow(color: Colors.orange, offset: Offset(2, 4)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildGlossyButton(BuildContext context,
      {required String label, required IconData icon, required List<Color> colors, required bool isSinglePlayer}) {
    return GestureDetector(
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => GamePage(isSinglePlayer: isSinglePlayer))),
      child: Container(
        width: 300,
        height: 75,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: colors, begin: Alignment.topCenter, end: Alignment.bottomCenter),
          borderRadius: BorderRadius.circular(40),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(color: colors.last.withOpacity(0.6), blurRadius: 12, offset: const Offset(0, 6)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: Stack(
            children: [
              // Shine Overlay
              Positioned(
                top: 0,
                child: Container(
                  width: 300,
                  height: 30,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.white.withOpacity(0.4), Colors.white.withOpacity(0.0)],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                ),
              ),
              Center(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(icon, color: Colors.white, size: 30),
                    const SizedBox(width: 15),
                    Text(
                      label,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFloatingIcon(IconData icon, double? top, double? left, Color color, {double? right, double? bottom}) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: Transform.rotate(
        angle: 0.5,
        child: Icon(icon, size: 80, color: color),
      ),
    );
  }
}