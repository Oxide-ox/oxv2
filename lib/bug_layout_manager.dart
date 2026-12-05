import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/neo.dart';

class BugLayoutManager {
  static const String _key = 'saved_bug_layout';

  // Ambil layout yang tersimpan
  static Future<String?> getSavedLayout() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_key);
  }

  // Simpan layout baru
  static Future<void> saveLayout(String layout) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, layout);
  }

  // Fungsi buat nampilin Popup (Dialog)
  static Future<String?> showLayoutPicker(BuildContext context, {String? currentLayout}) async {
    final options = [
      {'label': 'Orbit', 'icon': Icons.rotate_right_rounded},
      {'label': 'Geser', 'icon': Icons.swipe_rounded},
      {'label': 'Scroll', 'icon': Icons.swap_vert_rounded},
      {'label': 'Simple', 'icon': Icons.minimize_rounded},
    ];

    return showDialog<String>(
      context: context,
      barrierDismissible: false, // Biar user wajib milih (kalau pertama kali)
      builder: (ctx) {
        return Dialog(
          backgroundColor: Colors.transparent,
          child: NeoCard(
            color: Neo.white,
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'PILIH TAMPILAN BUG',
                  style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Silakan pilih tampilan yang kamu mau',
                  style: TextStyle(color: Neo.textMuted, fontSize: 12),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  alignment: WrapAlignment.center,
                  children: options.map((opt) {
                    final isSelected = currentLayout == opt['label'];
                    return GestureDetector(
                      onTap: () => Navigator.pop(ctx, opt['label']),
                      child: Container(
                        width: 100,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: isSelected ? Neo.yellow : Neo.cream,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Neo.black, width: 2.5),
                          boxShadow: const [BoxShadow(color: Neo.black, offset: Offset(2, 2))],
                        ),
                        child: Column(
                          children: [
                            Icon(opt['icon'] as IconData, color: Neo.black, size: 26),
                            const SizedBox(height: 6),
                            Text(opt['label'] as String, style: const TextStyle(color: Neo.black, fontSize: 12, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}