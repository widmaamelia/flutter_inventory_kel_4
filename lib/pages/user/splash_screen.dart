import 'dart:async';
import 'package:flutter/material.dart';
// import 'package:audioplayers/audioplayers.dart'; // Import library suara
import 'login_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  // Controller untuk berbagai gerakan
  late AnimationController _logoController;
  late AnimationController _textController;
  
  late Animation<double> _dropAnimation;
  late Animation<double> _rotateAnimation;
  late Animation<double> _fadeAnimation;
  
  // final AudioPlayer _audioPlayer = AudioPlayer();

  // Warna Tema Inventory
  final Color primaryAmber = const Color(0xFFF59E0B);
  final Color secondaryBlue = const Color(0xFF2563EB);

  @override
  void initState() {
    super.initState();

    // 1. Inisialisasi Animasi Logo (Jatuh dan Membal)
    _logoController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _dropAnimation = Tween<double>(begin: -150, end: 0).animate(
      CurvedAnimation(parent: _logoController, curve: Curves.bounceOut),
    );

    _rotateAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _logoController, curve: const Interval(0.0, 0.5, curve: Curves.easeInOut)),
    );

    // 2. Inisialisasi Animasi Teks (Fade In)
    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(_textController);

    _startAnimations();
  }

  void _startAnimations() async {
    // Putar Suara (Pastikan file ada di assets)
    // _audioPlayer.play(AssetSource('sounds/startup_chime.mp3')); 

    // Jalankan animasi logo
    _logoController.forward();

    // Tunggu sebentar lalu munculkan teks
    await Future.delayed(const Duration(milliseconds: 800));
    _textController.forward();

    // Timer Redirect ke Login (6 detik agar puas melihat animasi)
    Timer(const Duration(milliseconds: 6000), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          PageRouteBuilder(
            transitionDuration: const Duration(milliseconds: 1200),
            pageBuilder: (context, animation, secondaryAnimation) => const LoginPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return FadeTransition(opacity: animation, child: child);
            },
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _textController.dispose();
    // _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: Stack(
        children: [
          // Background Glow yang bergerak perlahan
          _buildAnimatedGlow(),

          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ANIMASI 1: LOGO JATUH + BERPUTAR
                AnimatedBuilder(
                  animation: _logoController,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, _dropAnimation.value),
                      child: Transform.rotate(
                        angle: _rotateAnimation.value * 0.2, // Sedikit miring saat jatuh
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: primaryAmber.withOpacity(0.3),
                          blurRadius: 40,
                          offset: const Offset(0, 15),
                        ),
                      ],
                    ),
                    child: Icon(Icons.inventory_2_rounded, size: 80, color: primaryAmber),
                  ),
                ),
                
                const SizedBox(height: 40),

                // ANIMASI 2: TEKS MUNCUL PERLAHAN (FADE)
                FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      const Text(
                        "STOCK MASTER",
                        style: TextStyle(
                          fontSize: 34,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 8,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "PREMIUM INVENTORY SYSTEM",
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 3,
                          color: secondaryBlue.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ANIMASI 3: LOADING BAR DI BAWAH
          Positioned(
            bottom: 80,
            left: 60,
            right: 60,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      minHeight: 4,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(primaryAmber),
                    ),
                  ),
                  const SizedBox(height: 15),
                  const Text(
                    "Sychronizing Warehouse Data...",
                    style: TextStyle(fontSize: 12, color: Colors.grey, letterSpacing: 1),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Efek dekorasi background
  Widget _buildAnimatedGlow() {
    return Stack(
      children: [
        Positioned(
          top: -50,
          right: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: primaryAmber.withOpacity(0.1),
            ),
          ),
        ),
        Positioned(
          bottom: -50,
          left: -50,
          child: Container(
            width: 300,
            height: 300,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: secondaryBlue.withOpacity(0.1),
            ),
          ),
        ),
      ],
    );
  }
}