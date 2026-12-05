import 'package:flutter/material.dart';
import '../theme/neo.dart'; // Sesuaikan path-nya

class BugGeserLayout extends StatefulWidget {
  final List<Map<String, dynamic>> listBug;
  final String selectedBugId;
  final ValueChanged<String> onSelectBug;

  const BugGeserLayout({
    super.key,
    required this.listBug,
    required this.selectedBugId,
    required this.onSelectBug,
  });

  @override
  State<BugGeserLayout> createState() => _BugGeserLayoutState();
}

class _BugGeserLayoutState extends State<BugGeserLayout> {
  late PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    // Cari index bug yang lagi kepilih
    final idx = widget.listBug.indexWhere((b) => b['bug_id'] == widget.selectedBugId);
    _currentIndex = idx != -1 ? idx : 0;
    
    _pageController = PageController(
      viewportFraction: 0.85, // Biar kartu sebelahnya keliatan dikit
      initialPage: _currentIndex,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // ─── AREA GESER KARTU ───
        SizedBox(
          height: 220, // Tinggi kartu
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() => _currentIndex = index);
              // Otomatis pilih bug pas kartunya digeser
              widget.onSelectBug(widget.listBug[index]['bug_id']);
            },
            itemCount: widget.listBug.length,
            itemBuilder: (ctx, i) {
              final bug = widget.listBug[i];
              final isSelected = widget.selectedBugId == bug['bug_id'];
              
              // Ambil nama bug dan deskripsi (kalau ada)
              final bugName = bug['bug_name'] ?? 'Unknown';
              final bugDesc = bug['bug_desc'] ?? bug['description'] ?? 'Tap untuk memilih bug ini';

              return AnimatedScale(
                scale: isSelected ? 1.0 : 0.9, // Kartu yang aktif lebih gede
                duration: const Duration(milliseconds: 300),
                child: GestureDetector(
                  onTap: () => widget.onSelectBug(bug['bug_id']),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 5),
                    decoration: BoxDecoration(
                      color: isSelected ? const Color(0xFF3B82F6) : Neo.white, // Biru kalau aktif
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Neo.black, width: 3),
                      boxShadow: [
                        BoxShadow(
                          color: Neo.black.withOpacity(isSelected ? 0.8 : 0.2),
                          blurRadius: 0,
                          offset: const Offset(5, 5),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Ikon Bug
                        Container(
                          width: 60, height: 60,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.white : const Color(0xFF3B82F6),
                            shape: BoxShape.circle,
                            border: Border.all(color: Neo.black, width: 2),
                          ),
                          child: Icon(
                            Icons.bug_report_rounded,
                            color: isSelected ? const Color(0xFF3B82F6) : Colors.white,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 16),
                        
                        // Nama Bug
                        Text(
                          bugName,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Neo.black,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 1.0,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        
                        // Deskripsi / Sub-judul
                        Text(
                          bugDesc,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isSelected ? Colors.white70 : Neo.textMuted,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),

        const SizedBox(height: 16),

        // ─── INDIKATOR TITIK-TITIK ───
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.listBug.length, (i) {
            final active = i == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: active ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: active ? const Color(0xFF3B82F6) : Neo.black.withOpacity(0.2),
                borderRadius: BorderRadius.circular(4),
                border: active ? Border.all(color: Neo.black, width: 1.5) : null,
              ),
            );
          }),
        ),

        const SizedBox(height: 12),

        // ─── TEKS PETUNJUK ───
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('👉 ', style: TextStyle(fontSize: 12)),
            Text(
              'Geser untuk ganti bug',
              style: TextStyle(
                color: Neo.black.withOpacity(0.6),
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Text(' 👈', style: TextStyle(fontSize: 12)),
          ],
        ),
      ],
    );
  }
}