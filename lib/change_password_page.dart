import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'theme/neo.dart';
import 'api.dart';


final baseUrl = Api.api;

class ChangePasswordPage extends StatefulWidget {
  final String username;
  final String sessionKey;

  const ChangePasswordPage({
    super.key,
    required this.username,
    required this.sessionKey,
  });

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final oldPassCtrl = TextEditingController();
  final newPassCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  bool isLoading = false;
  bool _obscureOld = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  double _strength = 0;
  String _strengthLabel = '';
  Color _strengthColor = Neo.textMuted;

  @override
  void initState() {
    super.initState();
    newPassCtrl.addListener(_evalStrength);
  }

  @override
  void dispose() {
    oldPassCtrl.dispose();
    newPassCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }

  void _evalStrength() {
    final p = newPassCtrl.text;
    double s = 0;
    if (p.length >= 8) s += 0.25;
    if (p.length >= 12) s += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(p)) s += 0.2;
    if (RegExp(r'[0-9]').hasMatch(p)) s += 0.2;
    if (RegExp(r'[!@#\$%^&*]').hasMatch(p)) s += 0.2;

    String label;
    Color color;
    if (p.isEmpty)      { s = 0; label = '';     color = Neo.textMuted; }
    else if (s < 0.4)  {        label = 'Lemah';  color = Neo.red; }
    else if (s < 0.7)  {        label = 'Sedang'; color = Neo.orange; }
    else               {        label = 'Kuat';   color = Neo.cyan; }

    setState(() {
      _strength = s;
      _strengthLabel = label;
      _strengthColor = color;
    });
  }

  Future<void> _changePassword() async {
    final oldPass = oldPassCtrl.text.trim();
    final newPass = newPassCtrl.text.trim();
    final confirmPass = confirmPassCtrl.text.trim();

    if (oldPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      _showResult('Semua field harus diisi.', success: false);
      return;
    }
    if (newPass != confirmPass) {
      _showResult('Password baru tidak cocok dengan konfirmasi.', success: false);
      return;
    }

    setState(() => isLoading = true);
    try {
      final res = await http.post(
        Uri.parse("$baseUrl/changepass"),
        body: {
          "username": widget.username,
          "oldPass": oldPass,
          "newPass": newPass,
          "sessionKey": widget.sessionKey,
        },
      );
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        _showResult('Password berhasil diubah!', success: true);
        oldPassCtrl.clear();
        newPassCtrl.clear();
        confirmPassCtrl.clear();
      } else {
        _showResult(data['message'] ?? 'Gagal mengubah password', success: false);
      }
    } catch (e) {
      _showResult('Koneksi error.', success: false);
    }
    setState(() => isLoading = false);
  }

  void _showResult(String msg, {required bool success}) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black54,
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: anim, child: child),
      ),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: NeoCard(
          color: Neo.white,
          borderColor: success ? Neo.cyan : Neo.red,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56, height: 56,
                decoration: BoxDecoration(
                  color: success ? Neo.cyan : Neo.red,
                  borderRadius: BorderRadius.circular(Neo.radiusM),
                  border: Border.all(color: Neo.black, width: 3),
                ),
                child: Icon(
                  success ? Icons.check_rounded : Icons.close_rounded,
                  color: Neo.white, size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                success ? 'Berhasil' : 'Gagal',
                style: const TextStyle(
                    color: Neo.black, fontSize: 18, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Text(msg,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Neo.textMuted, fontSize: 13, height: 1.5)),
              const SizedBox(height: 24),
              NeoButton(
                label: 'OK',
                color: Neo.yellow,
                onPressed: () => Navigator.pop(ctx),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Neo.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'GANTI PASSWORD',
          style: TextStyle(
            color: Neo.black,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
        child: Column(
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: Neo.pink,
                borderRadius: BorderRadius.circular(Neo.radiusM),
                border: Border.all(color: Neo.black, width: 4),
                boxShadow: Neo.shadow(offset: 8),
              ),
              child: const Icon(Icons.lock_reset_rounded, color: Neo.white, size: 38),
            ),
            const SizedBox(height: 16),
            const Text('Keamanan Akun',
                style: TextStyle(color: Neo.black, fontSize: 22, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text('Perbarui password secara berkala',
                style: TextStyle(color: Neo.textMuted, fontSize: 13)),

            const SizedBox(height: 28),

            NeoCard(
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Neo.yellow,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Neo.black, width: 2),
                    ),
                    child: const Icon(Icons.person_outline_rounded, color: Neo.black, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Akun', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                      Text(
                        widget.username,
                        style: const TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                  const Spacer(),
                  const NeoChip(label: 'AKTIF', color: Neo.cyan),
                ],
              ),
            ),

            const SizedBox(height: 28),

            NeoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(children: [
                    Icon(Icons.shield_rounded, color: Neo.black, size: 18),
                    SizedBox(width: 8),
                    Text('Perbarui Keamanan',
                        style: TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 4),
                  const Text('Masukkan password lama & baru',
                      style: TextStyle(color: Neo.textMuted, fontSize: 12)),
                  const SizedBox(height: 20),

                  _PasswordField(
                    controller: oldPassCtrl,
                    hint: 'Password Lama',
                    icon: Icons.lock_outline_rounded,
                    obscure: _obscureOld,
                    onToggle: () => setState(() => _obscureOld = !_obscureOld),
                  ),
                  const SizedBox(height: 14),
                  _PasswordField(
                    controller: newPassCtrl,
                    hint: 'Password Baru',
                    icon: Icons.vpn_key_outlined,
                    obscure: _obscureNew,
                    onToggle: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                  if (newPassCtrl.text.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: Stack(
                              children: [
                                Container(height: 6, color: Neo.cream),
                                AnimatedContainer(
                                  duration: const Duration(milliseconds: 300),
                                  height: 6,
                                  width: MediaQuery.of(context).size.width * _strength * 0.65,
                                  decoration: BoxDecoration(
                                    color: _strengthColor,
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          child: Text(
                            _strengthLabel,
                            key: ValueKey(_strengthLabel),
                            style: TextStyle(
                                color: _strengthColor, fontSize: 11, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  _PasswordField(
                    controller: confirmPassCtrl,
                    hint: 'Konfirmasi Password',
                    icon: Icons.enhanced_encryption_outlined,
                    obscure: _obscureConfirm,
                    onToggle: () => setState(() => _obscureConfirm = !_obscureConfirm),
                    matchState: confirmPassCtrl.text.isEmpty
                        ? null
                        : confirmPassCtrl.text == newPassCtrl.text,
                  ),

                  const SizedBox(height: 24),

                  NeoButton(
                    label: isLoading ? 'MEMPROSES...' : 'PERBARUI PASSWORD',
                    icon: isLoading ? Icons.hourglass_top_rounded : Icons.lock_reset_rounded,
                    color: Neo.pink,
                    textColor: Neo.white,
                    onPressed: isLoading ? null : _changePassword,
                  ),

                  const SizedBox(height: 16),

                  NeoCard(
                    color: Neo.cream,
                    flat: true,
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(children: [
                          Icon(Icons.shield_outlined, color: Neo.textMuted, size: 14),
                          SizedBox(width: 6),
                          Text('Tips keamanan',
                              style: TextStyle(color: Neo.black, fontSize: 11, fontWeight: FontWeight.w700)),
                        ]),
                        const SizedBox(height: 8),
                        ...[
                          'Minimal 8 karakter',
                          'Kombinasi huruf besar, angka & simbol',
                          'Hindari tanggal lahir atau nama',
                        ].map((t) => Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Row(
                                children: [
                                  const Icon(Icons.circle, color: Neo.textMuted, size: 4),
                                  const SizedBox(width: 8),
                                  Text(t, style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
                                ],
                              ),
                            )),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final bool obscure;
  final VoidCallback onToggle;
  final bool? matchState;

  const _PasswordField({
    required this.controller,
    required this.hint,
    required this.icon,
    required this.obscure,
    required this.onToggle,
    this.matchState,
  });

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    Color borderColor;
    if (widget.matchState == true) borderColor = Neo.cyan;
    else if (widget.matchState == false) borderColor = Neo.red;
    else if (_focused) borderColor = Neo.black;
    else borderColor = Neo.black;

    return Container(
      decoration: BoxDecoration(
        color: Neo.white,
        borderRadius: BorderRadius.circular(Neo.radiusM),
        border: Border.all(color: borderColor, width: _focused ? 3 : Neo.borderW),
        boxShadow: Neo.shadow(),
      ),
      child: TextField(
        controller: widget.controller,
        obscureText: widget.obscure,
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        onTap: () => setState(() => _focused = true),
        onEditingComplete: () => setState(() => _focused = false),
        style: const TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w600),
        cursorColor: Neo.black,
        decoration: InputDecoration(
          hintText: widget.hint,
          hintStyle: const TextStyle(color: Neo.textMuted, fontWeight: FontWeight.w500),
          prefixIcon: Icon(widget.icon, color: Neo.black, size: 20),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.matchState != null)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: Icon(
                    widget.matchState! ? Icons.check_circle_rounded : Icons.cancel_rounded,
                    color: widget.matchState! ? Neo.cyan : Neo.red, size: 18,
                  ),
                ),
              IconButton(
                icon: Icon(
                  widget.obscure ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                  color: Neo.textMuted, size: 20,
                ),
                onPressed: widget.onToggle,
              ),
            ],
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        ),
      ),
    );
  }
}
