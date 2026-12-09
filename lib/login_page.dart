import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'splash.dart';
import 'ceck_akun_page.dart'; // ✅ IMPORT HALAMAN CEK AKUN

import 'api.dart';
final baseUrl = Api.api;
import 'theme/neo.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage>
    with TickerProviderStateMixin {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool _obscurePass = true;
  String? _androidId;

  // ─── Animasi ───
  late final AnimationController _entranceCtrl;
  late final AnimationController _shakeCtrl;
  late final AnimationController _swingCtrl;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;
  late final Animation<double> _shake;
  late final Animation<double> _swing;

  @override
  void initState() {
    super.initState();
    // Animasi Muncul
    _entranceCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..forward();
    _fade = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic));

    // Animasi Getar (pas error)
    _shakeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shake = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0, end: -10), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10, end: 10), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10, end: -7), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -7, end: 7), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 7, end: 0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));

    // Animasi Ayunan (Swing)
    _swingCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    )..repeat(reverse: true);
    _swing = Tween<double>(begin: -0.01, end: 0.01).animate(
      CurvedAnimation(parent: _swingCtrl, curve: Curves.easeInOut),
    );

    _initLogin();
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    _shakeCtrl.dispose();
    _swingCtrl.dispose();
    userCtrl.dispose();
    passCtrl.dispose();
    super.dispose();
  }

  Future<void> _initLogin() async {
    try {
      final info = await DeviceInfoPlugin().androidInfo;
      _androidId = info.id;
    } catch (_) {
      _androidId = 'unknown';
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedUser = prefs.getString('username');
      final savedPass = prefs.getString('password');
      final savedKey = prefs.getString('key');

      if (savedUser != null && savedPass != null && savedKey != null) {
        final res = await http.get(Uri.parse(
            '$baseUrl/myInfo?username=$savedUser&password=$savedPass&androidId=$_androidId&key=$savedKey'));
        final data = jsonDecode(res.body);
        if (data['valid'] == true && mounted) {
          _goSplash(
            username: savedUser,
            password: savedPass,
            role: data['role'],
            sessionKey: data['key'],
            expiredDate: data['expiredDate'],
            listBug: _parseList(data['listBug']),
            listDoos: _parseList(data['listDDoS']),
            news: _parseList(data['news']),
          );
        }
      }
    } catch (_) {}
  }

  List<Map<String, dynamic>> _parseList(dynamic raw) =>
      (raw as List? ?? []).map((e) => Map<String, dynamic>.from(e as Map)).toList();

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;
    final username = userCtrl.text.trim();
    final password = passCtrl.text.trim();

    setState(() => _isLoading = true);

    try {
      final res = await http.post(Uri.parse('$baseUrl/validate'), body: {
        'username': username,
        'password': password,
        'androidId': _androidId ?? 'unknown',
      });
      final data = jsonDecode(res.body);

      if (data['expired'] == true) {
        _shakeCtrl.forward(from: 0);
        _showAlert(
          title: 'Akses Habis',
          message: 'Masa akses Anda telah berakhir.',
          type: _AlertType.warning,
          showContact: true,
        );
      } else if (data['valid'] != true) {
        _shakeCtrl.forward(from: 0);
        final msg = (data['message'] ?? '').toString().toLowerCase();
        if (msg.contains('perangkat') || msg.contains('device') || msg.contains('another')) {
          _showAlert(
            title: 'Sesi Aktif',
            message: 'Akun ini sedang login di perangkat lain.',
            type: _AlertType.warning,
          );
        } else {
          _showAlert(
            title: 'Login Gagal',
            message: 'Username atau password salah.',
            type: _AlertType.error,
          );
        }
      } else {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('username', username);
        await prefs.setString('password', password);
        await prefs.setString('key', data['key']);

        if (mounted) {
          _goSplash(
            username: username,
            password: password,
            role: data['role'],
            sessionKey: data['key'],
            expiredDate: data['expiredDate'],
            listBug: _parseList(data['listBug']),
            listDoos: _parseList(data['listDDoS']),
            news: _parseList(data['news']),
          );
        }
      }
    } catch (_) {
      _shakeCtrl.forward(from: 0);
      _showAlert(
        title: 'Koneksi Error',
        message: 'Gagal terhubung ke server. Periksa jaringan Anda.',
        type: _AlertType.error,
      );
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _goSplash({
    required String username,
    required String password,
    required String role,
    required String sessionKey,
    required String expiredDate,
    required List<Map<String, dynamic>> listBug,
    required List<Map<String, dynamic>> listDoos,
    required List<dynamic> news,
  }) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SplashScreen(
          username: username,
          password: password,
          role: role,
          sessionKey: sessionKey,
          expiredDate: expiredDate,
          listBug: listBug,
          listDoos: listDoos,
          news: news,
        ),
      ),
    );
  }

  void _showAlert({
    required String title,
    required String message,
    required _AlertType type,
    bool showContact = false,
  }) {
    final color = switch (type) {
      _AlertType.error => Neo.red,
      _AlertType.warning => Neo.yellow,
      _AlertType.success => Neo.lime,
    };
    final icon = switch (type) {
      _AlertType.error => Icons.error_rounded,
      _AlertType.warning => Icons.warning_amber_rounded,
      _AlertType.success => Icons.check_circle_rounded,
    };

    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeoCard(
          color: Neo.white,
          borderColor: Neo.black,
          padding: const EdgeInsets.all(24),
          radius: Neo.radiusL,
          borderW: Neo.borderWB,
          shadowOffset: 8,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Neo.black, width: 3),
                ),
                child: Icon(icon, color: Neo.black, size: 28),
              ),
              const SizedBox(height: 14),
              Text(
                title,
                style: const TextStyle(
                  color: Neo.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Neo.textMuted,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 20),
              if (showContact) ...[
                NeoButton(
                  label: 'Hubungi Admin',
                  icon: Icons.telegram_rounded,
                  color: Neo.cyan,
                  onPressed: () async {
                    Navigator.pop(ctx);
                    // GANTI USERNAME TELEGRAM LU
                    await launchUrl(Uri.parse('https://t.me/Virzofc'),
                        mode: LaunchMode.externalApplication);
                  },
                ),
                const SizedBox(height: 10),
              ],
              NeoButton(
                label: 'OK',
                color: Neo.white,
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
      backgroundColor: Neo.cream,
      body: NeoBackground(
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ─── 1. WELCOME BACK (PALING ATAS) ───
                      const Text(
                        "WELCOME BACK!",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                          color: Neo.black,
                          letterSpacing: 0.5,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        "Masuk untuk melanjutkan",
                        style: TextStyle(
                          color: Neo.textMuted,
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      
                      const SizedBox(height: 30),

                      // ─── 2. DARKFLAME + TALI (TANPA KOTAK) ───
                      SizedBox(
                        width: double.infinity,
                        height: 40,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // Garis Kiri
                            Positioned(
                              left: 0,
                              right: MediaQuery.of(context).size.width / 2 + 60,
                              child: Container(height: 3, color: Neo.black),
                            ),
                            // Garis Kanan
                            Positioned(
                              right: 0,
                              left: MediaQuery.of(context).size.width / 2 + 60,
                              child: Container(height: 3, color: Neo.black),
                            ),
                            // Teks DARKFLAME
                            const Text(
                              "OXIDE-OX",
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                                color: Neo.black,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),

                      // ─── 3. KOTAK FORM (AYUNAN) ───
                      AnimatedBuilder(
                        animation: _swing,
                        builder: (_, child) => Transform.rotate(
                          angle: _swing.value,
                          alignment: Alignment.topCenter,
                          child: child,
                        ),
                        child: AnimatedBuilder(
                          animation: _shake,
                          builder: (_, child) => Transform.translate(
                            offset: Offset(_shake.value, 0),
                            child: child,
                          ),
                          child: NeoCard(
                            color: Neo.white,
                            padding: const EdgeInsets.all(20),
                            radius: Neo.radiusL,
                            borderW: Neo.borderWB,
                            shadowOffset: 6,
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  NeoInput(
                                    controller: userCtrl,
                                    hint: 'Username',
                                    prefixIcon: Icons.person_rounded,
                                  ),
                                  const SizedBox(height: 12),
                                  NeoInput(
                                    controller: passCtrl,
                                    hint: 'Password',
                                    prefixIcon: Icons.lock_rounded,
                                    obscureText: _obscurePass,
                                  ),
                                  const SizedBox(height: 14),
                                  Row(
                                    children: [
                                      const SizedBox(width: 2),
                                      GestureDetector(
                                        onTap: () => setState(
                                            () => _obscurePass = !_obscurePass),
                                        child: Row(
                                          children: [
                                            Icon(
                                              _obscurePass
                                                  ? Icons.visibility_off_rounded
                                                  : Icons.visibility_rounded,
                                              color: Neo.black,
                                              size: 16,
                                            ),
                                            const SizedBox(width: 4),
                                            const Text(
                                              "Show password",
                                              style: TextStyle(
                                                color: Neo.black,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 20),
                                  NeoButton(
                                    label: _isLoading ? 'Loading...' : 'Login',
                                    icon: _isLoading
                                        ? null
                                        : Icons.login_rounded,
                                    color: Neo.yellow,
                                    height: 56,
                                    onPressed: _isLoading ? null : _login,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),

                      // ─── BUY AKSES ───
                      GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const BuyAccessPage()),
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: Neo.lime,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Neo.black, width: 3),
                            boxShadow: const [BoxShadow(color: Neo.black, offset: Offset(4, 4))],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_cart_rounded, color: Neo.black, size: 20),
                              SizedBox(width: 8),
                              Text('BUY AKSES', style: TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.0)),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),

                      // ─── 4. KOTAK CEK AKUN ───
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CekAkunPage()),
                          );
                        },
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          decoration: BoxDecoration(
                            color: Neo.cyan,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: Neo.black, width: 3),
                            boxShadow: const [
                              BoxShadow(color: Neo.black, offset: Offset(4, 4)),
                            ],
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_rounded, color: Neo.black, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'CEK AKUN',
                                style: TextStyle(
                                  color: Neo.black,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.0,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 12),

                      // ─── 5. KOTAK DEVELOPER (AYUNAN) ───
                      AnimatedBuilder(
                        animation: _swing,
                        builder: (_, child) => Transform.rotate(
                          angle: _swing.value * 0.5, // Ayunan lebih pelan
                          alignment: Alignment.topCenter,
                          child: child,
                        ),
                        child: GestureDetector(
                          onTap: () async {
                            // GANTI USERNAME TELEGRAM LU DI SINI
                            const url = 'https://t.me/RamzMd';
                            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              color: Neo.pink,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: Neo.black, width: 3),
                              boxShadow: const [
                                BoxShadow(color: Neo.black, offset: Offset(4, 4)),
                              ],
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.telegram_rounded, color: Neo.white, size: 20),
                                SizedBox(width: 8),
                                Text(
                                  'DEVELOPER',
                                  style: TextStyle(
                                    color: Neo.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                    letterSpacing: 1.0,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // ─── 6. FOOTER ───
                      const Text(
                        "© 2026 Oxide-ox",
                        style: TextStyle(
                          color: Neo.textMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}


class BuyAccessPage extends StatefulWidget {
  const BuyAccessPage({super.key});
  @override
  State<BuyAccessPage> createState() => _BuyAccessPageState();
}

class _BuyAccessPageState extends State<BuyAccessPage> {
  static const _roles = <Map<String, dynamic>>[
    {'name':'DEVELOPER','price':200000}, {'name':'CEO','price':170000},
    {'name':'ASSISTEN','price':150000}, {'name':'OWNER','price':130000},
    {'name':'MODERATOR','price':100000}, {'name':'PARTNER','price':80000},
    {'name':'ADMIN','price':65000}, {'name':'VIP','price':45000},
    {'name':'RESELLER','price':35000}, {'name':'MEMBER','price':20000},
  ];
  final _username = TextEditingController();
  final _password = TextEditingController();
  Map<String, dynamic> _selected = _roles.last;
  XFile? _proof;
  bool _sending = false;
  Timer? _statusTimer;
  String? _requestId;
  bool _decisionShown = false;
  final _picker = ImagePicker();

  @override
  void dispose() {
    _statusTimer?.cancel();
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _chooseProof() async {
    final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 82);
    if (file != null && mounted) setState(() => _proof = file);
  }

  Future<void> _submit() async {
    final username = _username.text.trim();
    final password = _password.text;
    if (username.length < 3 || password.length < 6 || _proof == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Isi username, password minimal 6 karakter, dan upload bukti transfer.')));
      return;
    }
    setState(() => _sending = true);
    try {
      final bytes = await _proof!.readAsBytes();
      final response = await http.post(
        Uri.parse('$baseUrl/access-purchase'),
        headers: {'Content-Type':'application/json'},
        body: jsonEncode({
          'role': _selected['name'],
          'username': username,
          'password': password,
          'proof': base64Encode(bytes),
        }),
      ).timeout(const Duration(seconds: 30));
      final data = jsonDecode(response.body);
      if (!mounted) return;
      if (response.statusCode >= 200 && response.statusCode < 300 && data['ok'] == true) {
        _requestId = data['id']?.toString();
        _startStatusPolling();
        showDialog(context: context, builder: (ctx) => AlertDialog(
          title: const Text('Permintaan terkirim'),
          content: const Text('Bukti transfer dan permintaan akun sudah dikirim ke OWNER. Halaman ini akan memeriksa keputusan ACC/TOLAK saat aplikasi terbuka.'),
          actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK'))],
        ));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text((data['error'] ?? 'Gagal mengirim permintaan.').toString())));
      }
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Tidak dapat terhubung ke server. Coba lagi nanti.')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _startStatusPolling() {
    _statusTimer?.cancel();
    _statusTimer = Timer.periodic(const Duration(seconds: 8), (_) async {
      if (!mounted || _requestId == null || _decisionShown) return;
      try {
        final uri = Uri.parse('$baseUrl/access-purchase/status').replace(queryParameters: {
          'username': _username.text.trim(), 'id': _requestId!,
        });
        final response = await http.get(uri).timeout(const Duration(seconds: 8));
        if (response.statusCode != 200) return;
        final data = jsonDecode(response.body);
        final status = data['status']?.toString();
        if (status != 'approved' && status != 'rejected') return;
        _decisionShown = true;
        _statusTimer?.cancel();
        if (!mounted) return;
        final approved = status == 'approved';
        showDialog(context: context, barrierDismissible: false, builder: (ctx) => AlertDialog(
          title: Text(approved ? 'Akun di-ACC OWNER' : 'Permintaan ditolak'),
          content: Text(approved
              ? 'Selamat akun anda sudah di ACC oleh OWNER silahkan login kembali'
              : 'mau apa bng? mau nipu? 😂'),
          actions: [
            if (approved) TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await launchUrl(Uri.parse('https://t.me/+4eDYymyg2lxmNDQ1'), mode: LaunchMode.externalApplication);
              },
              child: const Text('MASUK GRUP'),
            ),
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('OK')),
          ],
        ));
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Neo.cream,
    appBar: AppBar(title: const Text('BUY AKSES'), backgroundColor: Neo.yellow, foregroundColor: Neo.black),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      const Text('PILIH ROLE', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Neo.black)),
      const SizedBox(height: 10),
      ..._roles.map((role) {
        final selected = role['name'] == _selected['name'];
        final price = (role['price'] as int).toString().replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
        return Card(
          color: selected ? Neo.lime : Neo.white,
          child: ListTile(
            title: Text(role['name'], style: const TextStyle(fontWeight: FontWeight.w900, color: Neo.black)),
            subtitle: Text('${(role['price'] as int) ~/ 1000}K / $price', style: const TextStyle(color: Neo.black)),
            trailing: selected ? const Icon(Icons.check_circle, color: Neo.black) : const Icon(Icons.circle_outlined, color: Neo.black),
            onTap: () => setState(() => _selected = role),
          ),
        );
      }),
      const SizedBox(height: 12),
      const Text('QRIS PEMBAYARAN', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Neo.black)),
      const SizedBox(height: 8),
      ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(
        'https://files.catbox.moe/6bf5y4.jpg',
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const Padding(padding: EdgeInsets.all(16), child: Text('QRIS tidak dapat dimuat. Periksa koneksi internet.')),
      )),
      const SizedBox(height: 14),
      TextField(controller: _username, decoration: const InputDecoration(labelText: 'Username akun', border: OutlineInputBorder())),
      const SizedBox(height: 10),
      TextField(controller: _password, obscureText: true, decoration: const InputDecoration(labelText: 'Password akun (minimal 6 karakter)', border: OutlineInputBorder())),
      const SizedBox(height: 12),
      OutlinedButton.icon(onPressed: _sending ? null : _chooseProof, icon: const Icon(Icons.upload_file), label: Text(_proof == null ? 'UPLOAD BUKTI TRANSFER' : 'BUKTI TRANSFER DIPILIH')),
      const SizedBox(height: 14),
      ElevatedButton.icon(
        onPressed: _sending ? null : _submit,
        icon: _sending ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.send),
        label: Text(_sending ? 'MENGIRIM...' : 'KONFIRMASI'),
        style: ElevatedButton.styleFrom(backgroundColor: Neo.lime, foregroundColor: Neo.black, padding: const EdgeInsets.symmetric(vertical: 15)),
      ),
      const SizedBox(height: 10),
      const Text('Akun baru aktif setelah OWNER memeriksa pembayaran dan menekan ACC. Jangan gunakan password yang dipakai pada akun lain.', style: TextStyle(color: Neo.black, fontSize: 12)),
    ]),
  );
}

enum _AlertType { error, warning, success }