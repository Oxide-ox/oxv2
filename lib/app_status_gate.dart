import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';
import 'api.dart';
final baseUrl = Api.api;
/// Checks server-controlled update/maintenance flags before showing the app.
/// If the API is unreachable, the existing app remains usable.
class AppStatusGate extends StatefulWidget {
  final Widget child;
  const AppStatusGate({super.key, required this.child});

  @override
  State<AppStatusGate> createState() => _AppStatusGateState();
}

class _AppStatusGateState extends State<AppStatusGate> {
  Map<String, dynamic>? _status;
  Timer? _timer;
  bool _firstCheckDone = false;

  @override
  void initState() {
    super.initState();
    _refreshStatus();
    _timer = Timer.periodic(const Duration(seconds: 20), (_) => _refreshStatus());
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refreshStatus() async {
    try {
      final response = await http
          .get(Uri.parse('${baseUrl}/app-status'), headers: const {'Cache-Control': 'no-cache'})
          .timeout(const Duration(seconds: 5));
      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        if (decoded is Map<String, dynamic> && mounted) {
          setState(() {
            _status = decoded;
            _firstCheckDone = true;
          });
          return;
        }
      }
    } catch (_) {
      // Keep existing app available if the status endpoint is temporarily down.
    }
    if (mounted && !_firstCheckDone) setState(() => _firstCheckDone = true);
  }

  Future<void> _openUpdateUrl(String rawUrl) async {
    final uri = Uri.tryParse(rawUrl.trim());
    if (uri == null || !{'http', 'https'}.contains(uri.scheme) || !uri.hasAuthority) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    if (!_firstCheckDone) {
      return const Scaffold(
        backgroundColor: Color(0xFF050A12),
        body: Center(child: CircularProgressIndicator(color: Color(0xFF4A94E8))),
      );
    }

    final status = _status ?? const <String, dynamic>{};
    final maintenance = status['maintenanceEnabled'] == true;
    final update = status['updateEnabled'] == true;
    if (!maintenance && !update) return widget.child;

    final version = (status['version'] ?? 'terbaru').toString();
    final url = (status['updateUrl'] ?? '').toString();
    final message = (status['maintenanceMessage'] ?? 'Aplikasi sedang maintenance. Silakan coba lagi nanti.').toString();
    final title = maintenance ? 'APLIKASI SEDANG MAINTENANCE' : 'APK SEDANG UPDATE';
    final description = maintenance
        ? message
        : 'Pembaruan aplikasi tersedia. Silakan unduh versi $version untuk melanjutkan.';

    return Scaffold(
      backgroundColor: const Color(0xFF050A12),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 94,
                    height: 94,
                    decoration: BoxDecoration(
                      color: const Color(0xFF0E1E35),
                      borderRadius: BorderRadius.circular(26),
                      border: Border.all(color: const Color(0xFF2370BE)),
                    ),
                    child: Icon(maintenance ? Icons.build_circle_outlined : Icons.system_update_alt,
                        color: const Color(0xFF4A94E8), size: 52),
                  ),
                  const SizedBox(height: 28),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFFDEEEFB), fontSize: 21,
                          fontWeight: FontWeight.bold, letterSpacing: 1.1)),
                  const SizedBox(height: 14),
                  Text(description,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Color(0xFF9BB8D4), fontSize: 15, height: 1.6)),
                  if (update) ...[
                    const SizedBox(height: 12),
                    Text('Versi: $version', style: const TextStyle(color: Color(0xFF4A94E8), fontSize: 13)),
                    if (url.isNotEmpty) ...[
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _openUpdateUrl(url),
                          icon: const Icon(Icons.download_rounded),
                          label: const Text('UNDUH PEMBARUAN'),
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  TextButton.icon(
                    onPressed: _refreshStatus,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Periksa lagi'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
