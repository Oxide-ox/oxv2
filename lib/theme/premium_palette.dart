import 'package:flutter/material.dart';

/// Skema accent premium — navy gelap tetap, hanya warna glow yang berubah.
class AccentScheme {
  final String name;
  final String tag;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color glow;
  final Color bright;

  const AccentScheme({
    required this.name,
    required this.tag,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.glow,
    required this.bright,
  });

  LinearGradient get gradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary, secondary, tertiary],
      );

  LinearGradient get glowGradient => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [bright, glow],
      );
}

/// Daftar skema accent yang bisa dipilih lewat menu TEMA WARNA.
const List<AccentScheme> kAccentSchemes = [
  AccentScheme(
    name: 'Nebula',
    tag: 'Indigo · Violet',
    primary: Color(0xFF6366F1),
    secondary: Color(0xFF8B5CF6),
    tertiary: Color(0xFFD946EF),
    glow: Color(0xFF22D3EE),
    bright: Color(0xFF38BDF8),
  ),
  AccentScheme(
    name: 'Samudra',
    tag: 'Biru · Cyan',
    primary: Color(0xFF0EA5E9),
    secondary: Color(0xFF38BDF8),
    tertiary: Color(0xFF6366F1),
    glow: Color(0xFF22D3EE),
    bright: Color(0xFFBAE6FD),
  ),
  AccentScheme(
    name: 'Ungu Malam',
    tag: 'Violet · Magenta',
    primary: Color(0xFF8B5CF6),
    secondary: Color(0xFFA855F7),
    tertiary: Color(0xFFD946EF),
    glow: Color(0xFFC084FC),
    bright: Color(0xFFE9D5FF),
  ),
  AccentScheme(
    name: 'Karmin',
    tag: 'Merah · Mawar',
    primary: Color(0xFFF43F5E),
    secondary: Color(0xFFEF4444),
    tertiary: Color(0xFFE11D48),
    glow: Color(0xFFFB7185),
    bright: Color(0xFFFDA4AF),
  ),
  AccentScheme(
    name: 'Zamrud',
    tag: 'Hijau · Emerald',
    primary: Color(0xFF10B981),
    secondary: Color(0xFF34D399),
    tertiary: Color(0xFF059669),
    glow: Color(0xFF6EE7B7),
    bright: Color(0xFFA7F3D0),
  ),
  AccentScheme(
    name: 'Amber',
    tag: 'Oranye · Emas',
    primary: Color(0xFFF59E0B),
    secondary: Color(0xFFF97316),
    tertiary: Color(0xFFFBBF24),
    glow: Color(0xFFFDE68A),
    bright: Color(0xFFFEF3C7),
  ),
  AccentScheme(
    name: 'Monokrom',
    tag: 'Hitam · Putih',
    primary: Color(0xFFE5E7EB),
    secondary: Color(0xFF9CA3AF),
    tertiary: Color(0xFF6B7280),
    glow: Color(0xFFF9FAFB),
    bright: Color(0xFFFFFFFF),
  ),
];

/// Palet premium DarkVerse v8 — navy gelap + accent glow yang bisa diganti.
/// Semua halaman memakai konstanta ini supaya konsisten.
class AppPalette {
  AppPalette._();

  /// Skema accent aktif. Diubah oleh ThemeController via menu TEMA WARNA.
  static AccentScheme accent = kAccentSchemes.first;

  static void setAccent(AccentScheme scheme) => accent = scheme;

  // ===== Background / surface (tetap) =====
  static const Color bgDeep = Color(0xFF060A14);
  static const Color bgNavy = Color(0xFF0A1122);
  static const Color bgCard = Color(0xFF0D1530);
  static const Color bgElevated = Color(0xFF111B3A);
  static const Color bgInput = Color(0xFF0B1226);

  // ===== Accent glow (dinamis, ikut skema) =====
  static Color get indigo => accent.primary;
  static Color get violet => accent.secondary;
  static Color get fuchsia => accent.tertiary;
  static Color get cyan => accent.glow;
  static Color get sky => accent.bright;

  // ===== Status =====
  static const Color success = Color(0xFF34D399);
  static const Color warn = Color(0xFFFBBF24);
  static const Color danger = Color(0xFFF87171);

  // ===== Text =====
  static const Color textPrimary = Color(0xFFE6EAF6);
  static const Color textSecondary = Color(0xFF9AA6C2);
  static const Color textMuted = Color(0xFF5D6B8A);
  static const Color textSubtle = Color(0xFF3D4A66);

  // ===== Borders =====
  static const Color border = Color(0x333A4A8C);
  static Color get borderGlow => accent.primary.withValues(alpha: 0.40);

  // ===== Gradient utama (brand) =====
  static LinearGradient get brandGradient => accent.gradient;
  static LinearGradient get cyanGradient => accent.glowGradient;

  static LinearGradient glassGradient(Color a, Color b) => LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [a, b],
      );

  static List<BoxShadow> glowShadow(Color color, {double blur = 24}) => [
        BoxShadow(
          color: color.withValues(alpha: 0.35),
          blurRadius: blur,
          spreadRadius: 1,
        ),
      ];
}
