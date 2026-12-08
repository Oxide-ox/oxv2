// splash.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';
import 'dashboard_page.dart';

class SplashScreen extends StatefulWidget {
  final String username;
  final String password;
  final String role;
  final String expiredDate;
  final String sessionKey;
  final List<Map<String, dynamic>> listBug;
  final List<Map<String, dynamic>> listDoos;
  final List<dynamic> news;

  const SplashScreen({
    super.key,
    required this.username,
    required this.password,
    required this.role,
    required this.expiredDate,
    required this.sessionKey,
    required this.listBug,
    required this.listDoos,
    required this.news,
  });

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  VideoPlayerController? _videoCtrl;
  bool _videoReady = false;
  Timer? _autoSkipTimer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi Video
    _initVideo();

    // Otomatis skip setelah 4 detik
    _autoSkipTimer = Timer(const Duration(seconds: 4), _navigateToDashboard);
  }

  void _initVideo() {
    try {
      _videoCtrl = VideoPlayerController.asset('assets/videos/splash.mp4')
        ..initialize().then((_) {
          if (!mounted) return;
          setState(() => _videoReady = true);
          _videoCtrl!.setLooping(true);
          _videoCtrl!.setVolume(0);
          _videoCtrl!.play();
        }).catchError((_) {
          // Kalau video gagal load, biarin background hitam
          if (mounted) setState(() => _videoReady = false);
        });
    } catch (_) {}
  }

  @override
  void dispose() {
    _autoSkipTimer?.cancel();
    _videoCtrl?.dispose();
    super.dispose();
  }

  void _navigateToDashboard() {
    if (_navigated || !mounted) return;
    _navigated = true;
    
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => DashboardPage(
          username: widget.username,
          password: widget.password,
          role: widget.role,
          expiredDate: widget.expiredDate,
          sessionKey: widget.sessionKey,
          listBug: widget.listBug,
          listDoos: widget.listDoos,
          news: widget.news,
        ),
        transitionDuration: const Duration(milliseconds: 500),
        transitionsBuilder: (_, anim, __, child) {
          return FadeTransition(
            opacity: CurvedAnimation(parent: anim, curve: Curves.easeInOut),
            child: child,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // ─── 1. VIDEO BACKGROUND ───
          if (_videoReady && _videoCtrl != null)
            FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: _videoCtrl!.value.size.width,
                height: _videoCtrl!.value.size.height,
                child: VideoPlayer(_videoCtrl!),
              ),
            )
          else
            Container(color: Colors.black), // Fallback kalau video gak ada

          // ─── 2. OVERLAY GELAP (BIAR TEKS KEBACA) ───
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.3),
                  Colors.black.withOpacity(0.6),
                ],
              ),
            ),
          ),

          // ─── 3. KONTEN TENGAH (TEKS) ───
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Teks "THIS IS NCB"
                ShaderMask(
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [Colors.white, Colors.white70],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ).createShader(bounds),
                  child: const Text(
                    'THIS IS OX',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 48,
                      fontWeight: FontWeight.w900,
                      fontStyle: FontStyle.italic,
                      letterSpacing: 1.5,
                      height: 1.0,
                      shadows: [
                        Shadow(
                          color: Colors.black87,
                          offset: Offset(2, 2),
                          blurRadius: 5,
                        ),
                      ],
                    ),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                // Teks "the new project"
                const Text(
                  'the new project',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 1.5,
                  ),
                ),
                
                const SizedBox(height: 8),
                
                // Teks "powered by @ampulbyatim"
                const Text(
                  'powered by @SARXXGANTENG',
                  style: TextStyle(
                    color: Color(0xFF00E5FF), // Cyan
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          // ─── 4. TOMBOL LEWATI (POJOK KANAN BAWAH) ───
          Positioned(
            bottom: 40,
            right: 24,
            child: GestureDetector(
              onTap: _navigateToDashboard,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Colors.white24, width: 1),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 14),
                    SizedBox(width: 6),
                    Text(
                      'LEWATI',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}