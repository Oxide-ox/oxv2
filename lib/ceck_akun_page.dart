import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'api.dart'; 
import 'theme/neo.dart';

final baseUrl = Api.api;

class CekAkunPage extends StatefulWidget {
  const CekAkunPage({super.key});

  @override
  State<CekAkunPage> createState() => _CekAkunPageState();
}

class _CekAkunPageState extends State<CekAkunPage> {
  final _userCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _roleCtrl = TextEditingController(); // Opsional, buat nyocokin role
  bool _obscure = true;
  bool _isLoading = false;
  Map<String, dynamic>? _resultData;

  // Warna Tema Cek Akun
  final Color _bgSpace = const Color(0xFF0D1321);
  final Color _purpleNeon = const Color(0xFF8B5CF6);
  final Color _cardCream = const Color(0xFFF3F4E5);
  final Color _inputBlue = const Color(0xFFE0E7FF);

  Future<void> _cekAkun() async {
    final username = _userCtrl.text.trim();
    final password = _passCtrl.text.trim();
    final roleInput = _roleCtrl.text.trim().toLowerCase();

    if (username.isEmpty) {
      _showError('Username tidak boleh kosong!');
      return;
    }

    setState(() {
      _isLoading = true;
      _resultData = null;
    });

    try {
      // Hit API /myInfo dari backend lu
      final res = await http.get(Uri.parse(
        '$baseUrl/myInfo?username=$username&password=$password&androidId=cek_akun&key=cek_akun',
      )).timeout(const Duration(seconds: 10));

      final data = jsonDecode(res.body);

      if (data['valid'] == true) {
        final roleAkun = (data['role'] ?? 'member').toString().toLowerCase();
        
        // Kalau user ngisi role, cocokin
        if (roleInput.isNotEmpty && roleInput != roleAkun) {
          _showError('Role tidak cocok! Akun ini role: ${roleAkun.toUpperCase()}');
          setState(() => _isLoading = false);
          return;
        }

        setState(() {
          _resultData = {
            'status': 'AKTIF',
            'username': data['username'],
            'role': roleAkun.toUpperCase(),
            'expired': data['expiredDate'],
          };
        });
      } else {
        _showError(data['message'] ?? 'Akun tidak ditemukan atau password salah.');
      }
    } catch (e) {
      _showError('Koneksi Error. Periksa jaringan lu.');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Neo.red,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgSpace,
      body: Stack(
        children: [
          // ─── BACKGROUND BINTANG ───
          Positioned.fill(
            child: CustomPaint(painter: _StarPainter()),
          ),
          
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: Column(
                children: [
                  // ─── HEADER ───
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Tombol Back
                      GestureDetector(
                        onTap: () => Navigator.pop(context),
                        child: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: _cardCream,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.black, width: 3),
                          ),
                          child: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.black, size: 18),
                        ),
                      ),
                      // Badge Cek Akun
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: _purpleNeon,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: Colors.black, width: 3),
                        ),
                        child: const Text(
                          'CEK AKUN',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 12, letterSpacing: 1),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 30),

                  // ─── IKON SHIELD GLOW ───
                  Container(
                    width: 80, height: 80,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _purpleNeon,
                      boxShadow: [
                        BoxShadow(color: _purpleNeon.withOpacity(0.6), blurRadius: 40, spreadRadius: 10),
                      ],
                      border: Border.all(color: Colors.black, width: 3),
                    ),
                    child: const Icon(Icons.verified_user_rounded, color: Colors.white, size: 40),
                  ),

                  const SizedBox(height: 16),
                  const Text(
                    'CEK STATUS AKUN',
                    style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Cek apakah akun kamu online atau aktif',
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),

                  const SizedBox(height: 30),

                  // ─── KOTAK FORM UTAMA ───
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _cardCream,
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: Colors.black, width: 3),
                      boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(6, 6))],
                    ),
                    child: _resultData != null 
                      ? _buildResultCard() // Tampilkan hasil kalau udah dapet data
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildLabel('USERNAME'),
                            const SizedBox(height: 8),
                            _buildInput(
                              controller: _userCtrl,
                              hint: 'Masukkan username',
                              icon: Icons.person_rounded,
                            ),
                            
                            const SizedBox(height: 16),
                            _buildLabel('PASSWORD'),
                            const SizedBox(height: 8),
                            _buildInput(
                              controller: _passCtrl,
                              hint: 'Masukkan password',
                              icon: Icons.lock_rounded,
                              isPassword: true,
                            ),

                            const SizedBox(height: 16),
                            _buildLabel('ROLE (OPSIONAL)'),
                            const SizedBox(height: 8),
                            _buildInput(
                              controller: _roleCtrl,
                              hint: 'Contoh: member, owner, vip',
                              icon: Icons.badge_rounded,
                            ),

                            const SizedBox(height: 24),
                            
                            // Tombol Mulai Cek
                            GestureDetector(
                              onTap: _isLoading ? null : _cekAkun,
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                decoration: BoxDecoration(
                                  color: _purpleNeon,
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(color: Colors.black, width: 3),
                                  boxShadow: const [BoxShadow(color: Colors.black, offset: Offset(3, 3))],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (_isLoading)
                                      const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                    else ...[
                                      const Icon(Icons.play_circle_fill_rounded, color: Colors.white, size: 20),
                                      const SizedBox(width: 8),
                                      const Text(
                                        'MULAI CEK AKUN',
                                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1),
                                      ),
                                    ]
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                  ),
                  
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget label teks kecil di atas input
  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(color: Colors.black54, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 1.0),
    );
  }

  // Widget input form dengan gaya krem/biru
  Widget _buildInput({required TextEditingController controller, required String hint, required IconData icon, bool isPassword = false}) {
    return Container(
      decoration: BoxDecoration(
        color: _inputBlue,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black, width: 2.5),
      ),
      child: TextField(
        controller: controller,
        obscureText: isPassword ? _obscure : false,
        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: const TextStyle(color: Colors.black38, fontSize: 13),
          prefixIcon: Icon(icon, color: _purpleNeon, size: 20),
          suffixIcon: isPassword 
            ? IconButton(
                icon: Icon(_obscure ? Icons.visibility_off : Icons.visibility, color: _purpleNeon, size: 20),
                onPressed: () => setState(() => _obscure = !_obscure),
              )
            : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
      ),
    );
  }

  // Widget buat nampilin hasil cek akun
  Widget _buildResultCard() {
    final isActive = _resultData!['status'] == 'AKTIF';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(isActive ? Icons.check_circle_rounded : Icons.error_rounded, color: isActive ? Colors.green : Colors.red, size: 28),
            const SizedBox(width: 10),
            Text(
              isActive ? 'AKUN AKTIF' : 'AKUN TIDAK AKTIF',
              style: TextStyle(color: isActive ? Colors.green.shade800 : Colors.red, fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ],
        ),
        const SizedBox(height: 20),
        _buildInfoRow('Username', _resultData!['username']),
        _buildInfoRow('Role', _resultData!['role']),
        _buildInfoRow('Expired', _resultData!['expired']),
        const SizedBox(height: 24),
        GestureDetector(
          onTap: () => setState(() => _resultData = null),
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.black, width: 2),
            ),
            child: const Text('CEK AKUN LAIN', textAlign: TextAlign.center, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold)),
          ),
        )
      ],
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13, fontWeight: FontWeight.bold)),
          Text(value, style: const TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

// ─── CUSTOM PAINTER BINTANG ───
class _StarPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white..style = PaintingStyle.fill;
    final random = Random();
    
    // Gambar 50 bintang acak
    for (int i = 0; i < 50; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;
      
      // Biar ada yang redup
      final opacity = random.nextDouble() * 0.5 + 0.2;
      paint.color = Colors.white.withOpacity(opacity);
      
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}