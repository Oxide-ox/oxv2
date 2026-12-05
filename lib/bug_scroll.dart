import 'package:flutter/material.dart';
import '../theme/neo.dart';

class BugScrollLayout extends StatelessWidget {
  final List<Map<String, dynamic>> listBug;
  final String selectedBugId;
  final ValueChanged<String> onSelectBug;

  const BugScrollLayout({
    super.key,
    required this.listBug,
    required this.selectedBugId,
    required this.onSelectBug,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 200,
      decoration: BoxDecoration(border: Border.all(color: Neo.black, width: 2), borderRadius: BorderRadius.circular(8)),
      child: ListView.builder(
        itemCount: listBug.length,
        itemBuilder: (ctx, i) {
          final bug = listBug[i];
          final isSelected = selectedBugId == bug['bug_id'];
          return GestureDetector(
            onTap: () => onSelectBug(bug['bug_id']),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? Neo.yellow : Colors.transparent,
                border: const Border(bottom: BorderSide(color: Neo.black, width: 1)),
              ),
              child: Row(children: [
                Icon(isSelected ? Icons.radio_button_checked : Icons.radio_button_off, color: Neo.black, size: 18),
                const SizedBox(width: 12),
                Text(bug['bug_name'] ?? 'Bug', style: const TextStyle(color: Neo.black, fontWeight: FontWeight.bold)),
              ]),
            ),
          );
        },
      ),
    );
  }
}