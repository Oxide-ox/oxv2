import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController {
  // Warna dinamis
  static final ValueNotifier<Color> textColor = ValueNotifier<Color>(const Color(0xFFDEEEFB));
  static final ValueNotifier<Color> buttonColor = ValueNotifier<Color>(const Color(0xFF4A94E8));
  static final ValueNotifier<Color> backgroundColor = ValueNotifier<Color>(const Color(0xFF050A12));
  
  // Mode 2D / 3D & Rainbow
  static final ValueNotifier<bool> use3D = ValueNotifier<bool>(false);
  static final ValueNotifier<bool> rainbow = ValueNotifier<bool>(false);

  // 100 Pilihan Warna untuk Tema 3D
  static final List<Color> palette = List<Color>.generate(
    100,
    (i) => HSLColor.fromAHSL(
      1, (i * 3.6) % 360, 
      [0.92, 0.72, 0.52][(i ~/ 10) % 3], 
      [0.48, 0.62, 0.76, 0.88][(i ~/ 30) % 4]
    ).toColor(),
  );

  static Color get activeButton => rainbow.value ? palette[17] : buttonColor.value;

  // Simpan ke HP
  static Future<void> applyAndSave({required Color text, required Color button, required Color background}) async {
    textColor.value = text;
    buttonColor.value = button;
    backgroundColor.value = background;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('theme_text_color', text.value);
    await prefs.setInt('theme_button_color', button.value);
    await prefs.setInt('theme_background_color', background.value);
  }

  // Load pas aplikasi dibuka
  static Future<void> loadSaved() async {
    final prefs = await SharedPreferences.getInstance();
    textColor.value = Color(prefs.getInt('theme_text_color') ?? textColor.value.value);
    buttonColor.value = Color(prefs.getInt('theme_button_color') ?? buttonColor.value.value);
    backgroundColor.value = Color(prefs.getInt('theme_background_color') ?? backgroundColor.value.value);
  }
}