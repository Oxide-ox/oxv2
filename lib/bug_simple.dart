import 'package:flutter/material.dart';
import '../theme/neo.dart'; // Sesuaikan path-nya

class BugSimpleLayout extends StatelessWidget {
  final List<Map<String, dynamic>> listBug;
  final String selectedBugId;
  final ValueChanged<String> onSelectBug;

  const BugSimpleLayout({
    super.key,
    required this.listBug,
    required this.selectedBugId,
    required this.onSelectBug,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 Kolom
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.1, // Biar agak kotak gede
      ),
      itemCount: listBug.length,
      itemBuilder: (ctx, i) {
        final bug = listBug[i];
        final isSelected = selectedBugId == bug['bug_id'];
        final bugName = bug['bug_name'] ?? 'Unknown';

        return GestureDetector(
          onTap: () => onSelectBug(bug['bug_id']),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              // Warna Biru kalau dipilih, Putih kalau enggak
              color: isSelected ? const Color(0xFF3B82F6) : Neo.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Neo.black, width: 2.5),
              boxShadow: isSelected 
                  ? [const BoxShadow(color: Neo.black, offset: Offset(4, 4))]
                  : [],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Ikon Bug
                Icon(
                  Icons.bug_report_rounded,
                  size: 28,
                  color: isSelected ? Neo.white : const Color(0xFF3B82F6),
                ),
                const SizedBox(height: 12),
                
                // Nama Bug
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    bugName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: isSelected ? Neo.white : Neo.black,
                      fontSize: 11,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}