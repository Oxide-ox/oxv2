// lib/theme/neo.dart
import 'package:flutter/material.dart';
import 'theme_controller.dart';

class Neo {
  // ─── WARNA DASAR (Dinamis! Baca dari ThemeController) ───
  // Pake getter biar otomatis berubah kalo tema diganti
  static Color get bg => ThemeController.backgroundColor.value;
  static Color get black => ThemeController.textColor.value;
  
  // Warna pendukung (disesuaikan otomatis biar kontras)
  static Color get white => bg.computeLuminance() > 0.5 ? const Color(0xFF1A1A1A) : Colors.white;
  static Color get cream => bg.computeLuminance() > 0.5 ? const Color(0xFF2A2A2A) : const Color(0xFFF3EDE0);
  static Color get textMuted => black.withOpacity(0.55);

  // ─── WARNA AKSEN (Tetap) ───
  static const Color purple = Color(0xFF9D5CFF);
  static const Color blue = Color(0xFF3B82F6);
  static const Color cyan = Color(0xFF22D3EE);
  static const Color pink = Color(0xFFEC4899);
  static const Color orange = Color(0xFFF97316);
  static const Color red = Color(0xFFEF4444);
  static const Color yellow = Color(0xFFFACC15);

  // ─── LAYOUT & SHADOW ───
  static const double borderWB = 2.5;
  static const double radiusM = 12;
  static const double radiusL = 16;

  // Magic Shadow: Kalau mode 3D nyala, shadow jadi dobel & blur
  static List<BoxShadow> shadow({double offset = 3, Color? color}) {
    final is3D = ThemeController.use3D.value;
    final c = color ?? black;

    if (is3D) {
      return [
        BoxShadow(color: c, offset: Offset(offset, offset), blurRadius: 0),
        BoxShadow(color: c.withOpacity(0.3), offset: Offset(offset * 1.5, offset * 1.5), blurRadius: offset * 4, spreadRadius: 1),
      ];
    }
    return [BoxShadow(color: c, offset: Offset(offset, offset), blurRadius: 0)];
  }
}

// ─── WIDGET NEO CARD ───
class NeoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? borderColor;
  final double shadowOffset;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  const NeoCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.shadowOffset = 4,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    Widget content = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Neo.white,
        borderRadius: BorderRadius.circular(Neo.radiusM),
        border: Border.all(color: borderColor ?? Neo.black, width: Neo.borderWB),
        boxShadow: Neo.shadow(offset: shadowOffset, color: borderColor),
      ),
      child: child,
    );

    if (onTap != null) {
      return GestureDetector(onTap: onTap, child: content);
    }
    return content;
  }
}

// ─── WIDGET NEO CHIP ───
class NeoChip extends StatelessWidget {
  final String label;
  final Color color;
  const NeoChip({super.key, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: Neo.black, width: 1.5),
      ),
      child: Text(
        label,
        style: TextStyle(color: color.computeLuminance() > 0.5 ? Neo.black : Colors.white, fontSize: 10, fontWeight: FontWeight.w900),
      ),
    );
  }
}

// ─── WIDGET NEO BUTTON ───
class NeoButton extends StatelessWidget {
  final String label;
  final Color color;
  final Color textColor;
  final VoidCallback onPressed;

  const NeoButton({super.key, required this.label, required this.color, required this.textColor, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Neo.black, width: 2.5),
          boxShadow: Neo.shadow(offset: 3),
        ),
        child: Center(
          child: Text(label, style: TextStyle(color: textColor, fontWeight: FontWeight.w900, letterSpacing: 1)),
        ),
      ),
    );
  }
}

// ─── WIDGET NEO SECTION HEADER ───
class NeoSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Color color;

  const NeoSectionHeader({super.key, required this.title, this.subtitle, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8), border: Border.all(color: Neo.black, width: 2)),
          child: Icon(icon, color: Colors.white, size: 16),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
            if (subtitle != null) Text(subtitle!, style: TextStyle(color: Neo.textMuted, fontSize: 11)),
          ],
        ),
      ],
    );
  }
}