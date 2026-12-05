import 'dart:async';
import 'package:flutter/material.dart';

class FingerprintGatePage extends StatefulWidget {
  const FingerprintGatePage({super.key});

  @override
  State<FingerprintGatePage> createState() => _FingerprintGatePageState();
}

class _FingerprintGatePageState extends State<FingerprintGatePage> with TickerProviderStateMixin {
  bool _isScanning = false;
  String _statusText = 'TEKAN UNTUK MASUK';

  // ─── Progress Scan ───
  double _scanProgress = 0.0;
  Timer? _scanTimer;

  // ─── Timer Jam ───
  Timer? _clockTimer;
  DateTime _now = DateTime.now();

  // Animasi
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // Timer update jam tiap detik
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _scanTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _scanFingerprint() async {
    if (_isScanning || !mounted) return;

    setState(() {
      _isScanning = true;
      _scanProgress = 0.0;
      _statusText = 'MEMINDAI SIDIK JARI...';
    });

    // Simulasi loading 0% - 100% (Durasi 2 detik)
    _scanTimer = Timer.periodic(const Duration(milliseconds: 20), (timer) {
      if (!mounted) return;
      setState(() {
        _scanProgress += 0.01;
        if (_scanProgress >= 1.0) {
          _scanProgress = 1.0;
          timer.cancel();
          _statusText = 'AKSES DITERIMA!';
          
          // Kasih delay dikit biar user liat 100%
          Future.delayed(const Duration(milliseconds: 500), () {
            if (mounted) Navigator.of(context).pushReplacementNamed('/landing');
          });
        }
      });
    });
  }

  String _formatTime(DateTime dt) {
    String pad(int n) => n.toString().padLeft(2, '0');
    return '${pad(dt.hour)}:${pad(dt.minute)}:${pad(dt.second)}';
  }

  String _formatDate(DateTime dt) {
    const days = ['Senin', 'Selasa', 'Rabu', 'Kamis', 'Jumat', 'Sabtu', 'Minggu'];
    const months = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF050505), // Hitam pekat
              Color(0xFF0A1525), // Biru gelap
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // ═══════════════════════════════════════
                // ─── BAGIAN ATAS: INFO APK, JAM, TENTANG ───
                // ═══════════════════════════════════════
                Column(
                  children: [
                    const SizedBox(height: 20),
                    
                    // ⏰ JAM & TANGGAL
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.03),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        children: [
                          Text(
                            _formatTime(_now),
                            style: const TextStyle(
                              color: Colors.cyanAccent,
                              fontSize: 42,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 4.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _formatDate(_now),
                            style: const TextStyle(color: Colors.white54, fontSize: 13, letterSpacing: 1.0),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 30),

                    // 🛡️ TENTANG APLIKASI DARKFLAME
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.02),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.white12),
                      ),
                      child: Column(
                        children: [
                          // Logo
                          Container(
                            width: 60, height: 60,
                            decoration: BoxDecoration(
                              color: Colors.black,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.cyanAccent.withOpacity(0.8), width: 2),
                              boxShadow: [
                                BoxShadow(color: Colors.cyanAccent.withOpacity(0.2), blurRadius: 20, spreadRadius: 5),
                              ],
                            ),
                            child: const Icon(Icons.local_fire_department_rounded, color: Colors.cyanAccent, size: 30),
                          ),
                          const SizedBox(height: 12),
                          // Nama App
                          const Text(
                            'DARKFLAME',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3.0,
                            ),
                          ),
                          const SizedBox(height: 4),
                          // Versi & Status
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                width: 6, height: 6,
                                decoration: const BoxDecoration(color: Colors.greenAccent, shape: BoxShape.circle),
                              ),
                              const SizedBox(width: 6),
                              const Text(
                                'SYSTEM ONLINE • v6.0.0',
                                style: TextStyle(color: Colors.white54, fontSize: 10, letterSpacing: 1.0),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          // Deskripsi Singkat
                          const Text(
                            'Platform Bug WhatsApp Crasher No.1 di Indonesia. Cepat, Stabil, dan Aman.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: Colors.white38, fontSize: 11, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                // ═══════════════════════════════════════
                // ─── BAGIAN BAWAH: TOMBOL SCAN & PROGRESS ───
                // ═══════════════════════════════════════
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Column(
                    children: [
                      AnimatedBuilder(
                        animation: _pulseAnimation,
                        builder: (context, child) {
                          return Transform.scale(
                            scale: _isScanning ? _pulseAnimation.value : 1.0,
                            child: GestureDetector(
                              onTap: _isScanning ? null : _scanFingerprint,
                              child: Container(
                                width: 130,
                                height: 130,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: _isScanning ? Colors.cyanAccent.withOpacity(0.1) : Colors.white10,
                                  border: Border.all(
                                    color: _isScanning ? Colors.cyanAccent : Colors.white24, 
                                    width: 3
                                  ),
                                  boxShadow: [
                                    if (_isScanning)
                                      BoxShadow(
                                        color: Colors.cyanAccent.withOpacity(0.4),
                                        blurRadius: 40,
                                        spreadRadius: 10,
                                      ),
                                  ],
                                ),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    // Lingkaran Progress Loading
                                    if (_isScanning)
                                      SizedBox(
                                        width: 130, height: 130,
                                        child: CircularProgressIndicator(
                                          value: _scanProgress,
                                          strokeWidth: 5,
                                          color: Colors.cyanAccent,
                                          backgroundColor: Colors.white10,
                                        ),
                                      ),
                                    Icon(
                                      Icons.fingerprint,
                                      size: 75,
                                      color: _isScanning ? Colors.cyanAccent : Colors.white70,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Text(
                        _statusText,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: _isScanning ? Colors.cyanAccent : Colors.white,
                          letterSpacing: 1.5,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      if (_isScanning) ...[
                        const SizedBox(height: 8),
                        Text(
                          '${(_scanProgress * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Colors.cyanAccent,
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 8),
                        const Text(
                          'Akses ditolak tanpa sidik jari',
                          style: TextStyle(fontSize: 11, color: Colors.white30),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}