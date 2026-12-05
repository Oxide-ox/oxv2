// bug_orbit.dart
import 'dart:math';
import 'package:flutter/material.dart';
import '../theme/neo.dart';

class BugOrbitLayout extends StatefulWidget {
  final List<Map<String, dynamic>> listBug;
  final String selectedBugId;
  final ValueChanged<String> onSelectBug;

  const BugOrbitLayout({
    super.key,
    required this.listBug,
    required this.selectedBugId,
    required this.onSelectBug,
  });

  @override
  State<BugOrbitLayout> createState() => _BugOrbitLayoutState();
}

class _BugOrbitLayoutState extends State<BugOrbitLayout> with SingleTickerProviderStateMixin {
  late AnimationController _rotationCtrl;
  double _manualRotation = 0.0; // Buat nyimpen putaran manual dari geseran jari

  @override
  void initState() {
    super.initState();
    // ✅ Animasi muter otomatis tanpa henti
    _rotationCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20), // 20 detik muter 1 putaran penuh
    )..repeat();
  }

  @override
  void dispose() {
    _rotationCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final int totalBug = widget.listBug.length;

    return Container(
      height: 340, // Sedikit dilebarin biar teks bawah gak mepet
      width: double.infinity,
      decoration: BoxDecoration(
        color: Neo.cream,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Neo.black, width: 2),
      ),
      // ✅ Pake LayoutBuilder biar ukuran lingkaran otomatis nyesuaiin
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double maxWidth = constraints.maxWidth;
          // Radius maksimal 110, tapi kalau layar kecil ikut mengecil
          final double radius = min(maxWidth / 2.5, 110.0); 
          
          return GestureDetector(
            onPanUpdate: (details) {
              setState(() {
                _manualRotation += details.delta.dx * 0.01;
              });
            },
            child: Stack(
              alignment: Alignment.center,
              children: [
                // 1. Garis Lingkaran Luar
                Container(
                  width: radius * 2,
                  height: radius * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Neo.black.withOpacity(0.15),
                      width: 2,
                    ),
                  ),
                ),

                // 2. Titik-Titik Bug yang Muter
                if (totalBug > 0)
                  AnimatedBuilder(
                    animation: _rotationCtrl,
                    builder: (context, child) {
                      // Gabungin putaran otomatis + manual
                      final double currentAngle = (_rotationCtrl.value * 2 * pi) + _manualRotation;
                      
                      return SizedBox(
                        width: radius * 2,
                        height: radius * 2,
                        child: Stack(
                          alignment: Alignment.center,
                          children: List.generate(totalBug, (index) {
                            // Hitung posisi X dan Y
                            final double angle = (2 * pi / totalBug) * index + currentAngle;
                            final double x = radius * cos(angle);
                            final double y = radius * sin(angle);

                            final bug = widget.listBug[index];
                            final isSelected = widget.selectedBugId == bug['bug_id'];

                            return Transform.translate(
                              offset: Offset(x, y),
                              child: GestureDetector(
                                onTap: () => widget.onSelectBug(bug['bug_id']),
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    color: isSelected ? Neo.orange : Neo.black,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Neo.white, width: 2),
                                    boxShadow: [
                                      BoxShadow(
                                        color: isSelected ? Neo.orange.withOpacity(0.5) : Neo.black.withOpacity(0.3),
                                        blurRadius: isSelected ? 10 : 5,
                                        offset: const Offset(2, 2),
                                      ),
                                    ],
                                  ),
                                  child: Icon(
                                    Icons.shield_rounded,
                                    color: isSelected ? Neo.black : Neo.white,
                                    size: 20,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      );
                    },
                  ),

                // 3. Lingkaran Tengah (Angka & Info)
                Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Neo.cyan,
                    shape: BoxShape.circle,
                    border: Border.all(color: Neo.black, width: 3),
                    boxShadow: [
                      BoxShadow(
                        color: Neo.black.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(3, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$totalBug',
                          style: const TextStyle(
                            color: Neo.black,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            height: 1,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'ITEM',
                          style: TextStyle(
                            color: Neo.black,
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 4. Nama Bug Aktif di Bawah
                Positioned(
                  bottom: 20,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Neo.white.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Neo.black, width: 1.5),
                    ),
                    child: Text(
                      widget.listBug.firstWhere(
                        (b) => b['bug_id'] == widget.selectedBugId,
                        orElse: () => {'bug_name': 'PILIH BUG'},
                      )['bug_name'] ?? 'PILIH BUG',
                      style: const TextStyle(
                        color: Neo.black,
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.5,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}