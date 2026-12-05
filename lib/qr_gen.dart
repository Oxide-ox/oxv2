import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'theme/neo.dart';

class QrGeneratorPage extends StatefulWidget {
  const QrGeneratorPage({super.key});

  @override
  State<QrGeneratorPage> createState() => _QrGeneratorPageState();
}

class _QrGeneratorPageState extends State<QrGeneratorPage> {
  final TextEditingController _textController = TextEditingController();
  bool _isLoading = false;
  Uint8List? _qrImage;
  String? _errorMessage;

  Future<void> _generateQR() async {
    final text = _textController.text.trim();
    if (text.isEmpty) {
      setState(() {
        _errorMessage = "Text tidak boleh kosong.";
        _qrImage = null;
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
      _qrImage = null;
    });

    final encodedText = Uri.encodeComponent(text);
    final url = Uri.parse("https://api.siputzx.my.id/api/tools/text2qr?text=$encodedText");

    try {
      final response = await http.get(url);
      if (response.statusCode == 200) {
        setState(() {
          _qrImage = response.bodyBytes;
          _errorMessage = null;
        });
      } else {
        setState(() {
          _errorMessage = "Gagal generate QR Code.";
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

  Future<void> _shareQR() async {
    if (_qrImage == null) return;

    try {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/qr_code_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(_qrImage!);

      await Share.shareXFiles([XFile(file.path)],
        text: 'QR Code dari: ${_textController.text}',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('Error sharing: $e'),
          backgroundColor: Neo.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Neo.black, width: 2),
          ),
        ));
      }
    }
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
          'QR GENERATOR',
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
                      controller: _textController,
                      hint: 'Masukkan Text/URL',
                      prefixIcon: Icons.text_fields_rounded,
                    ),
                    const SizedBox(height: 14),
                    NeoButton(
                      label: _isLoading ? 'GENERATING...' : 'GENERATE QR',
                      icon: _isLoading ? Icons.hourglass_top_rounded : Icons.qr_code_rounded,
                      color: Neo.purple,
                      textColor: Neo.white,
                      onPressed: _isLoading ? null : _generateQR,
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

              if (_qrImage != null)
                Expanded(
                  child: NeoCard(
                    child: Column(
                      children: [
                        NeoCard(
                          color: Neo.white,
                          borderColor: Neo.purple,
                          child: Image.memory(_qrImage!),
                        ),
                        const SizedBox(height: 14),
                        NeoButton(
                          label: 'SHARE QR CODE',
                          icon: Icons.share_rounded,
                          color: Neo.yellow,
                          onPressed: _shareQR,
                        ),
                      ],
                    ),
                  ),
                ),

              if (_qrImage == null && !_isLoading && _errorMessage == null)
                Expanded(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 80, height: 80,
                          decoration: BoxDecoration(
                            color: Neo.purple,
                            borderRadius: BorderRadius.circular(Neo.radiusM),
                            border: Border.all(color: Neo.black, width: Neo.borderW),
                            boxShadow: Neo.shadow(),
                          ),
                          child: const Icon(Icons.qr_code_scanner_rounded, color: Neo.white, size: 40),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Generate QR Code',
                          style: TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Masukkan text atau URL untuk membuat QR Code',
                          style: TextStyle(color: Neo.textMuted, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                      ],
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
