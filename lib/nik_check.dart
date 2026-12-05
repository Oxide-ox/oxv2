import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter/services.dart';
import 'theme/neo.dart';

class NikCheckerPage extends StatefulWidget {
  const NikCheckerPage({super.key});

  @override
  State<NikCheckerPage> createState() => _NikCheckerPageState();
}

class _NikCheckerPageState extends State<NikCheckerPage> with SingleTickerProviderStateMixin {
  final TextEditingController _nikController = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _data;
  String? _errorMessage;

  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
  }

  @override
  void dispose() {
    _nikController.dispose();
    _animController.dispose();
    super.dispose();
  }

  Future<void> _checkNik() async {
    final nik = _nikController.text.trim();
    if (nik.isEmpty) {
      setState(() {
        _errorMessage = "NIK tidak boleh kosong.";
        _data = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _data = null;
    });

    final url = Uri.parse("https://api.siputzx.my.id/api/tools/nik-checker?nik=$nik");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        final json = jsonDecode(response.body);
        if (json['status'] == true && json['data'] != null) {
          setState(() {
            _data = json['data'];
            _errorMessage = null;
          });
          _animController.forward(from: 0);
        } else {
          setState(() {
            _errorMessage = "Data tidak ditemukan atau NIK tidak valid.";
          });
        }
      } else {
        setState(() {
          _errorMessage = "Gagal mengambil data dari server.";
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = "Terjadi kesalahan: $e";
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildCategoryCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return NeoCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: Neo.cyan,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Neo.black, width: 2),
                ),
                child: Icon(icon, color: Neo.black, size: 16),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  color: Neo.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow({
    required String label,
    required String? value,
    VoidCallback? onCopy,
  }) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();

    return NeoCard(
      color: Neo.cream,
      flat: true,
      padding: const EdgeInsets.all(10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(color: Neo.textMuted, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
          if (onCopy != null)
            GestureDetector(
              onTap: onCopy,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Neo.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Neo.black, width: 2),
                ),
                child: const Icon(Icons.copy_rounded, color: Neo.black, size: 14),
              ),
            ),
        ],
      ),
    );
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$label disalin ke clipboard'),
      backgroundColor: Neo.black,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Neo.yellow, width: 2),
      ),
      duration: const Duration(seconds: 2),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.white,
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Neo.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'NIK CHECK',
          style: TextStyle(
            color: Neo.black,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              NeoCard(
                child: Column(
                  children: [
                    NeoInput(
                      controller: _nikController,
                      hint: 'Contoh: 5206085405880001',
                      prefixIcon: Icons.credit_card_rounded,
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 14),
                    NeoButton(
                      label: _isLoading ? 'MEMPROSES...' : 'CEK DATA NIK',
                      icon: _isLoading ? Icons.hourglass_top_rounded : Icons.search_rounded,
                      color: Neo.cyan,
                      onPressed: _isLoading ? null : _checkNik,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              if (_errorMessage != null)
                NeoCard(
                  color: Neo.red,
                  child: Row(
                    children: [
                      const Icon(Icons.error_outline_rounded, color: Neo.white, size: 18),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(_errorMessage!,
                            style: const TextStyle(color: Neo.white, fontSize: 13, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 16),

              if (_data != null)
                Expanded(
                  child: FadeTransition(
                    opacity: _fadeAnimation,
                    child: SingleChildScrollView(
                      child: Column(
                        children: [
                          _buildCategoryCard(
                            title: "IDENTITAS DIRI",
                            icon: Icons.person_rounded,
                            children: [
                              _buildInfoRow(label: "NIK", value: _data!["nik"]?.toString(),
                                  onCopy: () => _copyToClipboard(_data!["nik"]?.toString() ?? "", "NIK")),
                              _buildInfoRow(label: "Nama Lengkap", value: _data!["data"]["nama"]?.toString(),
                                  onCopy: () => _copyToClipboard(_data!["data"]["nama"]?.toString() ?? "", "Nama")),
                              _buildInfoRow(label: "Jenis Kelamin", value: _data!["data"]["kelamin"]?.toString()),
                              _buildInfoRow(label: "Tempat Lahir", value: _data!["data"]["tempat_lahir"]?.toString(),
                                  onCopy: () => _copyToClipboard(_data!["data"]["tempat_lahir"]?.toString() ?? "", "Tempat Lahir")),
                              _buildInfoRow(label: "Usia", value: _data!["data"]["usia"]?.toString()),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildCategoryCard(
                            title: "DATA DOMISILI",
                            icon: Icons.location_on_rounded,
                            children: [
                              _buildInfoRow(label: "Provinsi", value: _data!["data"]["provinsi"]?.toString()),
                              _buildInfoRow(label: "Kabupaten/Kota", value: _data!["data"]["kabupaten"]?.toString()),
                              _buildInfoRow(label: "Kecamatan", value: _data!["data"]["kecamatan"]?.toString()),
                              _buildInfoRow(label: "Kelurahan/Desa", value: _data!["data"]["kelurahan"]?.toString()),
                              _buildInfoRow(label: "Alamat Lengkap", value: _data!["data"]["alamat"]?.toString(),
                                  onCopy: () => _copyToClipboard(_data!["data"]["alamat"]?.toString() ?? "", "Alamat")),
                              _buildInfoRow(label: "TPS", value: _data!["data"]["tps"]?.toString()),
                            ],
                          ),
                          const SizedBox(height: 12),
                          _buildCategoryCard(
                            title: "INFORMASI TAMBAHAN",
                            icon: Icons.info_rounded,
                            children: [
                              _buildInfoRow(label: "Zodiak", value: _data!["data"]["zodiak"]?.toString()),
                              _buildInfoRow(label: "Ultah Mendatang", value: _data!["data"]["ultah_mendatang"]?.toString()),
                              _buildInfoRow(label: "Pasaran", value: _data!["data"]["pasaran"]?.toString()),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
