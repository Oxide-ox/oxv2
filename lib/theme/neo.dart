import 'package:flutter/material.dart';

/// Neobrutalism Design System — Saweria-inspired.
///
/// Aturan utama:
/// - Border hitam tebal (3-4px) di setiap container.
/// - Shadow keras (offset, NO blur, solid black).
/// - Warna solid cerah (no gradient halus).
/// - Sudut sedikit rounded (8-14), atau fully sharp.
/// - Tipografi tebal dan uppercase untuk heading.
class Neo {
  // ── Palette (Saweria-ish + brutalist accent) ──────────────────────────
  static const Color yellow     = Color(0xFFFFC93C); // Saweria yellow
  static const Color pink       = Color(0xFFFF5C8A);
  static const Color purple     = Color(0xFF6B4EFF);
  static const Color cyan       = Color(0xFF00D9C0);
  static const Color lime       = Color(0xFFB8FF3D);
  static const Color orange     = Color(0xFFFF6B1A);
  static const Color red        = Color(0xFFFF3B3B);
  static const Color blue       = Color(0xFF4D8EFF);
  static const Color cream      = Color(0xFFFFF4D6);
  static const Color bg         = Color(0xFFFFFBEB); // warm cream background
  static const Color bgDark     = Color(0xFF1A1A1A);
  static const Color black      = Color(0xFF0A0A0A);
  static const Color textDark   = Color(0xFF0A0A0A);
  static const Color textMuted  = Color(0xFF6B6B6B);
  static const Color white      = Color(0xFFFFFFFF);

  // ── Shape & spacing ───────────────────────────────────────────────────
  static const double borderW   = 3.0;
  static const double borderWB  = 4.0; // big elements
  static const double radiusS   = 8.0;
  static const double radiusM   = 12.0;
  static const double radiusL   = 16.0;
  static const double shadowOff = 6.0; // drop shadow offset

  // ── Drop shadow preset (hard shadow) ──────────────────────────────────
  static List<BoxShadow> shadow({Color? color, double offset = shadowOff}) {
    return [
      BoxShadow(
        color: color ?? black,
        offset: Offset(offset, offset),
        blurRadius: 0,
        spreadRadius: 0,
      ),
    ];
  }

  static List<BoxShadow> shadowPressed() => const [];
}

/// ──────────────────────────────────────────────────────────────────────
///  NEO CARD — kontainer dasar dengan border tebal + hard shadow.
/// ──────────────────────────────────────────────────────────────────────
class NeoCard extends StatelessWidget {
  final Widget child;
  final Color? color;
  final Color? borderColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double borderW;
  final double shadowOffset;
  final VoidCallback? onTap;
  final bool flat;

  const NeoCard({
    super.key,
    required this.child,
    this.color,
    this.borderColor,
    this.width,
    this.height,
    this.padding = const EdgeInsets.all(16),
    this.radius = Neo.radiusM,
    this.borderW = Neo.borderW,
    this.shadowOffset = Neo.shadowOff,
    this.onTap,
    this.flat = false,
  });

  @override
  Widget build(BuildContext context) {
    final card = Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? Neo.white,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? Neo.black, width: borderW),
        boxShadow: flat ? const [] : Neo.shadow(offset: shadowOffset),
      ),
      child: child,
    );

    if (onTap == null) return card;

    return StatefulBuilder(builder: (context, setState) {
      return Listener(
        onPointerDown: (_) => setState(() {}),
        onPointerUp: (_) => setState(() {}),
        child: GestureDetector(
          onTap: onTap,
          child: card,
        ),
      );
    });
  }
}

/// ──────────────────────────────────────────────────────────────────────
///  NEO BUTTON — tombol chunky dengan hard shadow yang "turun" saat tekan.
/// ──────────────────────────────────────────────────────────────────────
class NeoButton extends StatefulWidget {
  final String label;
  final IconData? icon;
  final Color? color;
  final Color? textColor;
  final VoidCallback? onPressed;
  final double height;
  final double radius;
  final double borderW;
  final double shadowOffset;
  final bool expand;
  final Widget? trailing;

  const NeoButton({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.textColor,
    this.onPressed,
    this.height = 56,
    this.radius = Neo.radiusM,
    this.borderW = Neo.borderW,
    this.shadowOffset = Neo.shadowOff,
    this.expand = true,
    this.trailing,
  });

  @override
  State<NeoButton> createState() => _NeoButtonState();
}

class _NeoButtonState extends State<NeoButton> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final disabled = widget.onPressed == null;
    final offset = _pressed ? 0.0 : widget.shadowOffset;
    final dy = _pressed ? widget.shadowOffset : 0.0;

    final btn = AnimatedContainer(
      duration: const Duration(milliseconds: 80),
      curve: Curves.easeOut,
      width: widget.expand ? double.infinity : null,
      height: widget.height,
      transform: Matrix4.translationValues(0, dy, 0),
      decoration: BoxDecoration(
        color: disabled ? Neo.cream : (widget.color ?? Neo.yellow),
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: Neo.black, width: widget.borderW),
        boxShadow: disabled ? [] : Neo.shadow(offset: offset),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: widget.expand ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (widget.icon != null) ...[
            Icon(widget.icon, color: widget.textColor ?? Neo.black, size: 20),
            const SizedBox(width: 10),
          ],
          Text(
            widget.label.toUpperCase(),
            style: TextStyle(
              color: widget.textColor ?? Neo.black,
              fontSize: 14.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          if (widget.trailing != null) ...[
            const SizedBox(width: 8),
            widget.trailing!,
          ],
        ],
      ),
    );

    return GestureDetector(
      onTapDown: disabled ? null : (_) => setState(() => _pressed = true),
      onTapUp: disabled ? null : (_) => setState(() => _pressed = false),
      onTapCancel: disabled ? null : () => setState(() => _pressed = false),
      onTap: disabled ? null : widget.onPressed,
      child: btn,
    );
  }
}

/// ──────────────────────────────────────────────────────────────────────
///  NEO CHIP — label kecil dengan border (badge/tag).
/// ──────────────────────────────────────────────────────────────────────
class NeoChip extends StatelessWidget {
  final String label;
  final Color? color;
  final IconData? icon;

  const NeoChip({super.key, required this.label, this.color, this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color ?? Neo.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Neo.black, width: 2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: Neo.black),
            const SizedBox(width: 4),
          ],
          Text(
            label.toUpperCase(),
            style: const TextStyle(
              color: Neo.black,
              fontSize: 10.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.6,
            ),
          ),
        ],
      ),
    );
  }
}

/// ──────────────────────────────────────────────────────────────────────
///  NEO INPUT — text field brutalist (border tebal, no underline).
/// ──────────────────────────────────────────────────────────────────────
class NeoInput extends StatelessWidget {
  final TextEditingController? controller;
  final String? hint;
  final IconData? prefixIcon;
  final bool obscureText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final bool readOnly;
  final int? maxLines;

  const NeoInput({
    super.key,
    this.controller,
    this.hint,
    this.prefixIcon,
    this.obscureText = false,
    this.keyboardType,
    this.onChanged,
    this.readOnly = false,
    this.maxLines = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Neo.white,
        borderRadius: BorderRadius.circular(Neo.radiusM),
        border: Border.all(color: Neo.black, width: Neo.borderW),
        boxShadow: Neo.shadow(),
      ),
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        onChanged: onChanged,
        readOnly: readOnly,
        maxLines: obscureText ? 1 : maxLines,
        style: const TextStyle(
          color: Neo.black,
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          filled: false,
          hintText: hint,
          hintStyle: const TextStyle(
            color: Neo.textMuted,
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: prefixIcon != null
              ? Icon(prefixIcon, color: Neo.black, size: 20)
              : null,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 16,
          ),
        ),
      ),
    );
  }
}

/// ──────────────────────────────────────────────────────────────────────
///  NEO SECTION HEADER — judul section bold uppercase.
/// ──────────────────────────────────────────────────────────────────────
class NeoSectionHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData? icon;
  final Color? color;

  const NeoSectionHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null) ...[
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color ?? Neo.yellow,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Neo.black, width: 2),
            ),
            child: Icon(icon, size: 14, color: Neo.black),
          ),
          const SizedBox(width: 8),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title.toUpperCase(),
                style: const TextStyle(
                  color: Neo.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: const TextStyle(
                    color: Neo.textMuted,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// ──────────────────────────────────────────────────────────────────────
///  Background gradient mesh halus (tetap brutalist-friendly).
/// ──────────────────────────────────────────────────────────────────────
class NeoBackground extends StatelessWidget {
  final Widget child;
  final List<Color>? colors;

  const NeoBackground({super.key, required this.child, this.colors});

  @override
  Widget build(BuildContext context) {
    final palette = colors ?? [Neo.cream, Neo.yellow, Neo.pink];
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: palette,
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: child,
    );
  }
}
