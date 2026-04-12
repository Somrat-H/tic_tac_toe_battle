import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'home_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _animationController.forward();

    Timer(const Duration(milliseconds: 3000), () {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomePage()),
      );
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Battle Palette
    const Color bgDark = Color(0xFF081C15); // Deep Forest Green
    const Color neonYellow = Color(0xFFFFE700);
    const Color battleRed = Color(0xFFFF003D);
    const Color battleCyan = Color(0xFF00E5FF);

    return Scaffold(
      backgroundColor: bgDark,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.5,
            colors: [Color(0xFF1B4332), bgDark],
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Background battle particles (X's and O's)
            _buildBattleIcons(battleRed, battleCyan),

            ScaleTransition(
              scale: _scaleAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Top Logo Icon
                    _buildBattleLogo(),
                    const SizedBox(height: 30),

                    // Main Title: TIC TAC TOE
                    _buildGameTitle("TIC TAC TOE", neonYellow),

                    const SizedBox(height: 10),

                    // Subtitle: BATTLE
                    _buildBattleSubtitle("BATTLE", battleRed),

                    const SizedBox(height: 40),

                    // Loading Indicator
                    const SizedBox(
                      width: 40,
                      height: 40,
                      child: CircularProgressIndicator(
                        color: neonYellow,
                        strokeWidth: 3,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBattleLogo() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white10,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white24, width: 2),
        boxShadow: [
          Shadow(color: Colors.cyanAccent.withOpacity(0.5), blurRadius: 20).toBoxShadow(),
        ],
      ),
      child: const Icon(Icons.grid_3x3_rounded, size: 80, color: Colors.orangeAccent),
    );
  }

  Widget _buildGameTitle(String text, Color color) {
    return Text(
      text,
      style: GoogleFonts.bangers(
        fontSize: 50,
        color: color,
        letterSpacing: 4,
        shadows: [
          const Shadow(color: Colors.black, offset: Offset(4, 4)),
          Shadow(color: color.withOpacity(0.5), blurRadius: 15),
        ],
      ),
    );
  }

  Widget _buildBattleSubtitle(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(5),
        boxShadow: [
          Shadow(color: color, blurRadius: 10).toBoxShadow(),
        ],
      ),
      child: Text(
        text,
        style: GoogleFonts.pressStart2p(
          fontSize: 18,
          color: Colors.white,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }

  Widget _buildBattleIcons(Color c1, Color c2) {
    return Opacity(
      opacity: 0.1,
      child: Stack(
        children: [
          Positioned(top: 100, left: 50, child: _floatingIcon(Icons.close, c1, 40)),
          Positioned(bottom: 100, right: 50, child: _floatingIcon(Icons.circle_outlined, c2, 40)),
          Positioned(top: 200, right: 80, child: _floatingIcon(Icons.close, c1, 20)),
          Positioned(bottom: 250, left: 80, child: _floatingIcon(Icons.circle_outlined, c2, 20)),
        ],
      ),
    );
  }

  Widget _floatingIcon(IconData icon, Color color, double size) {
    return Transform.rotate(
      angle: 0.5,
      child: Icon(icon, color: color, size: size),
    );
  }
}

// Extension to convert Shadow to BoxShadow easily
extension ShadowToBoxShadow on Shadow {
  BoxShadow toBoxShadow() => BoxShadow(
        color: color,
        offset: offset,
        blurRadius: blurRadius,
      );
}