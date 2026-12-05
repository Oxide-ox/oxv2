// theme/theme_3d_page.dart
import 'dart:math';
import 'package:flutter/material.dart';
import 'theme_controller.dart';

class Theme3DPage extends StatefulWidget {
  const Theme3DPage({super.key});
  @override
  State<Theme3DPage> createState() => _Theme3DPageState();
}

class _Theme3DPageState extends State<Theme3DPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion =
      AnimationController(vsync: this, duration: const Duration(seconds: 7))
        ..repeat();
  late Color _draftText = ThemeController.textColor.value;
  late Color _draftButton = ThemeController.buttonColor.value;
  late Color _draftBackground = ThemeController.backgroundColor.value;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    ThemeController.loadSaved().then((_) {
      if (!mounted) return;
      setState(() {
        _draftText = ThemeController.textColor.value;
        _draftButton = ThemeController.buttonColor.value;
        _draftBackground = ThemeController.backgroundColor.value;
      });
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([
          ThemeController.textColor,
          ThemeController.buttonColor,
          ThemeController.backgroundColor,
          ThemeController.use3D,
          ThemeController.rainbow,
          _motion,
        ]),
        builder: (context, _) {
          final accent = _draftButton;
          final text = ThemeController.rainbow.value
              ? ThemeController.palette[(DateTime.now().second * 7) % 100]
              : _draftText;
          final bg = _draftBackground;
          final angle = _motion.value * pi * 2;
          return Container(
            color: bg,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              children: [
                Text('PUSAT TEMA',
                    style: TextStyle(
                        color: text,
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 2)),
                const SizedBox(height: 5),
                Text('Warna teks, tombol, background • masing-masing 100 pilihan',
                    style: TextStyle(color: text.withOpacity(.72))),
                const SizedBox(height: 16),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                        colors: [accent.withOpacity(.25), bg],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: accent, width: 1.5),
                  ),
                  child: Center(
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0025)
                        ..rotateX(ThemeController.use3D.value
                            ? sin(angle) * .32
                            : 0)
                        ..rotateY(ThemeController.use3D.value ? angle : 0),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [
                            BoxShadow(
                                color: accent.withOpacity(.55),
                                blurRadius: 28,
                                spreadRadius: 3)
                          ],
                        ),
                        child: Icon(
                            ThemeController.use3D.value
                                ? Icons.view_in_ar_rounded
                                : Icons.crop_square_rounded,
                            size: 52,
                            color: text),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _section('MODE TAMPILAN', text, bg, [
                  Row(children: [
                    Expanded(
                        child: _modeButton('Tema 2D', Icons.crop_square_rounded,
                            false, accent, text)),
                    const SizedBox(width: 10),
                    Expanded(
                        child: _modeButton('Tema 3D', Icons.view_in_ar_rounded,
                            true, accent, text)),
                  ]),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => ThemeController.rainbow.value =
                        !ThemeController.rainbow.value,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(ThemeController.rainbow.value
                        ? 'Warna-warni: AKTIF'
                        : 'Aktifkan tema warna-warni'),
                    style: OutlinedButton.styleFrom(
                        foregroundColor: text,
                        side: BorderSide(color: accent),
                        minimumSize: const Size.fromHeight(44)),
                  ),
                ]),
                const SizedBox(height: 12),
                _paletteSection('WARNA TEKS (100 PILIHAN)', text, _draftText,
                    (c) => _draftText = c),
                const SizedBox(height: 12),
                _paletteSection('WARNA TOMBOL (100 PILIHAN)', text,
                    _draftButton, (c) => _draftButton = c),
                const SizedBox(height: 12),
                _paletteSection('WARNA BACKGROUND (100 PILIHAN)', text,
                    _draftBackground, (c) => _draftBackground = c),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _applying
                        ? null
                        : () async {
                            setState(() => _applying = true);
                            try {
                              await ThemeController.applyAndSave(
                                  text: _draftText,
                                  button: _draftButton,
                                  background: _draftBackground);
                              if (mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text(
                                            'Tema berhasil diterapkan ke aplikasi dan disimpan.')));
                            } catch (e) {
                              if (mounted)
                                ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                        content:
                                            Text('Gagal menyimpan tema: $e')));
                            } finally {
                              if (mounted) setState(() => _applying = false);
                            }
                          },
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(_applying
                        ? 'MENERAPKAN...'
                        : 'TERAPKAN TEMA KE SEMUA HALAMAN'),
                    style: FilledButton.styleFrom(
                        backgroundColor: _draftButton,
                        foregroundColor: _draftText,
                        padding: const EdgeInsets.symmetric(vertical: 16)),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                      color: bg.withOpacity(.85),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: accent)),
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('PRATINJAU LANGSUNG',
                            style: TextStyle(
                                color: text, fontWeight: FontWeight.w900)),
                        const SizedBox(height: 8),
                        Text('Contoh teks mengikuti warna teks pilihan.',
                            style: TextStyle(color: text)),
                        const SizedBox(height: 10),
                        FilledButton(
                            onPressed: () {},
                            style: FilledButton.styleFrom(
                                backgroundColor: accent,
                                foregroundColor: text),
                            child: const Text('Contoh tombol')),
                        Text(
                            'Tema 2D/3D dan pilihan warna diterapkan ke tema aplikasi.',
                            style:
                                TextStyle(color: text.withOpacity(.7), fontSize: 12)),
                      ]),
                ),
              ],
            ),
          );
        },
      );

  Widget _section(String title, Color text, Color bg, List<Widget> children) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: bg.withOpacity(.9),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: ThemeController.activeButton.withOpacity(.7))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  color: text,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.1)),
          const SizedBox(height: 10),
          ...children,
        ]),
      );

  Widget _paletteSection(
          String title, Color text, Color selectedColor, ValueChanged<Color> onSelect) =>
      Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
            color: ThemeController.backgroundColor.value.withOpacity(.92),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
                color: ThemeController.activeButton.withOpacity(.55))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title,
              style: TextStyle(
                  color: text,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .5)),
          const SizedBox(height: 12),
          Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(ThemeController.palette.length, (i) {
                final color = ThemeController.palette[i];
                final selected = color.value == selectedColor.value;
                return GestureDetector(
                  onTap: () => setState(() => onSelect(color)),
                  child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                          color: color,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                              color: selected ? Colors.white : Colors.white24,
                              width: selected ? 3 : 1),
                          boxShadow: selected
                              ? [
                                  BoxShadow(
                                      color: color.withOpacity(.6),
                                      blurRadius: 9)
                                ]
                              : null),
                      child: selected
                          ? const Icon(Icons.check,
                              color: Colors.white, size: 18)
                          : null),
                );
              })),
        ]),
      );

  Widget _modeButton(
      String label, IconData icon, bool threeD, Color accent, Color text) {
    final active = ThemeController.use3D.value == threeD;
    return OutlinedButton.icon(
      onPressed: () => setState(() => ThemeController.use3D.value = threeD),
      style: OutlinedButton.styleFrom(
          backgroundColor: active ? accent.withOpacity(.22) : Colors.transparent,
          foregroundColor: text,
          side: BorderSide(color: active ? accent : text.withOpacity(.35)),
          padding: const EdgeInsets.symmetric(vertical: 13)),
      icon: Icon(icon),
      label: Text(label,
          maxLines: 1, style: const TextStyle(fontSize: 12)),
    );
  }
}