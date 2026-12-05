import 'api.dart';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'theme/neo.dart';

class BugSenderPage extends StatefulWidget {
  final String sessionKey;
  final String username;
  final String role;

  const BugSenderPage({
    super.key,
    required this.sessionKey,
    required this.username,
    required this.role,
  });

  @override
  State<BugSenderPage> createState() => _BugSenderPageState();
}

class _BugSenderPageState extends State<BugSenderPage> {
  List<dynamic> senderList = [];
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    _fetchSenders();
  }

  Future<void> _fetchSenders() async {
    setState(() { isLoading = true; errorMessage = null; });
    try {
      final res = await http.get(
        Uri.parse("http://lann-china.pteroq.biz.id:2996/mySender?key=${widget.sessionKey}"),
        headers: {'Content-Type': 'application/json'},
      );
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["valid"] == true) {
          setState(() => senderList = data["connections"] ?? []);
        } else {
          setState(() => errorMessage = data["message"] ?? "Failed to fetch");
        }
      } else {
        setState(() => errorMessage = "Server error: ${res.statusCode}");
      }
    } catch (e) {
      setState(() => errorMessage = "Connection failed");
    } finally {
      setState(() { isLoading = false; });
    }
  }

  Future<void> _addSender(String number) async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          "http://lann-china.pteroq.biz.id:2996/getPairing?key=${widget.sessionKey}&number=$number"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["valid"] == true) {
          _showPairingCodeDialog(number, data['pairingCode']);
        } else {
          _toast(data['message'] ?? "Failed", error: true);
        }
      } else {
        _toast("Server error: ${res.statusCode}", error: true);
      }
    } catch (_) {
      _toast("Connection failed", error: true);
    } finally {
      setState(() => isLoading = false);
      _fetchSenders();
    }
  }

  Future<void> _deleteSender(String senderId) async {
    setState(() => isLoading = true);
    try {
      final res = await http.delete(Uri.parse(
          "http://lann-china.pteroq.biz.id:2996/deleteSender?key=${widget.sessionKey}&id=$senderId"));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        if (data["valid"] == true) {
          _toast("Sender deleted successfully");
          _fetchSenders();
        } else {
          _toast(data["message"] ?? "Failed", error: true);
        }
      } else {
        _toast("Server error: ${res.statusCode}", error: true);
      }
    } catch (_) {
      _toast("Connection failed", error: true);
    } finally {
      setState(() => isLoading = false);
    }
  }

  void _toast(String msg, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Row(children: [
        Icon(error ? Icons.error_outline : Icons.check_circle_outline, color: Neo.white, size: 18),
        const SizedBox(width: 10),
        Expanded(child: Text(msg, style: const TextStyle(color: Neo.white, fontWeight: FontWeight.w600))),
      ]),
      backgroundColor: error ? Neo.red : Neo.cyan,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Neo.black, width: 2),
      ),
    ));
  }

  void _showAddSenderDialog() {
    final phoneCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeoCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Row(children: [
                Icon(Icons.add_link_rounded, color: Neo.orange, size: 20),
                SizedBox(width: 10),
                Text('Tambah Sender',
                    style: TextStyle(color: Neo.black, fontSize: 17, fontWeight: FontWeight.w900)),
              ]),
              const SizedBox(height: 16),
              NeoInput(controller: phoneCtrl, hint: '628xxx', prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone),
              const SizedBox(height: 16),
              Row(children: [
                Expanded(
                  child: NeoButton(label: 'BATAL', color: Neo.cream, onPressed: () => Navigator.pop(ctx)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: NeoButton(label: 'CONNECT', icon: Icons.link_rounded, color: Neo.cyan,
                      textColor: Neo.white,
                      onPressed: () {
                        final num = phoneCtrl.text.trim();
                        if (num.isEmpty) { _toast('Masukkan nomor telepon', error: true); return; }
                        Navigator.pop(ctx);
                        _addSender(num);
                      }),
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  void _showPairingCodeDialog(String number, String code) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeoCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60, height: 60,
                decoration: BoxDecoration(
                  color: Neo.orange,
                  borderRadius: BorderRadius.circular(Neo.radiusM),
                  border: Border.all(color: Neo.black, width: 3),
                  boxShadow: Neo.shadow(offset: 8),
                ),
                child: const Icon(Icons.phonelink_lock_rounded, color: Neo.white, size: 28),
              ),
              const SizedBox(height: 16),
              const Text('Kode Pairing',
                  style: TextStyle(color: Neo.black, fontSize: 20, fontWeight: FontWeight.w900)),
              const SizedBox(height: 6),
              Text('Nomor: $number',
                  style: const TextStyle(color: Neo.textMuted, fontSize: 13)),
              const SizedBox(height: 20),
              NeoCard(
                color: Neo.cream,
                borderColor: Neo.orange,
                child: Text(code,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Neo.black, fontSize: 32, fontWeight: FontWeight.w900,
                        letterSpacing: 8, fontFamily: 'monospace')),
              ),
              const SizedBox(height: 12),
              NeoButton(
                label: 'SALIN KODE',
                icon: Icons.copy_rounded,
                color: Neo.yellow,
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: code));
                  _toast('Kode disalin!');
                },
              ),
              const SizedBox(height: 10),
              NeoCard(
                color: Neo.cream,
                flat: true,
                padding: const EdgeInsets.all(10),
                child: const Row(children: [
                  Icon(Icons.info_outline_rounded, color: Neo.textMuted, size: 14),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text('Buka WhatsApp > Linked Devices > Link a device > Enter code',
                        style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              NeoButton(label: 'SELESAI & REFRESH', icon: Icons.check_rounded, color: Neo.cyan,
                  textColor: Neo.white,
                  onPressed: () { Navigator.pop(ctx); _fetchSenders(); }),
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
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Bug Sender',
                style: TextStyle(color: Neo.black, fontSize: 17, fontWeight: FontWeight.w900)),
            Text('${senderList.length} sender aktif',
                style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
          ],
        ),
        actions: [
          IconButton(
            icon: isLoading
                ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Neo.black))
                : const Icon(Icons.refresh_rounded, color: Neo.black),
            onPressed: isLoading ? null : _fetchSenders,
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: isLoading && senderList.isEmpty
          ? const Center(child: CircularProgressIndicator(color: Neo.black))
          : errorMessage != null && senderList.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 72, height: 72,
                        decoration: BoxDecoration(
                          color: Neo.red,
                          borderRadius: BorderRadius.circular(Neo.radiusM),
                          border: Border.all(color: Neo.black, width: 3),
                        ),
                        child: const Icon(Icons.wifi_off_rounded, color: Neo.white, size: 32),
                      ),
                      const SizedBox(height: 20),
                      const Text('Koneksi Gagal',
                          style: TextStyle(color: Neo.black, fontSize: 20, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text(errorMessage ?? '', textAlign: TextAlign.center,
                          style: const TextStyle(color: Neo.textMuted, fontSize: 13)),
                      const SizedBox(height: 20),
                      NeoButton(label: 'COBA LAGI', icon: Icons.refresh_rounded, color: Neo.yellow,
                          onPressed: _fetchSenders),
                    ],
                  ),
                )
              : senderList.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 90, height: 90,
                            decoration: BoxDecoration(
                              color: Neo.yellow,
                              shape: BoxShape.circle,
                              border: Border.all(color: Neo.black, width: 4),
                              boxShadow: Neo.shadow(offset: 8),
                            ),
                            child: const Icon(FontAwesomeIcons.whatsapp, color: Neo.black, size: 38),
                          ),
                          const SizedBox(height: 24),
                          const Text('Belum Ada Sender',
                              style: TextStyle(color: Neo.black, fontSize: 20, fontWeight: FontWeight.w900)),
                          const SizedBox(height: 10),
                          const Text('Tambah WhatsApp sender pertama\nuntuk mulai mengirim pesan.',
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Neo.textMuted, fontSize: 14, height: 1.5)),
                          const SizedBox(height: 30),
                          NeoButton(label: 'TAMBAH SENDER', icon: Icons.add_rounded, color: Neo.cyan,
                              textColor: Neo.white, onPressed: _showAddSenderDialog),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _fetchSenders,
                      color: Neo.black,
                      child: ListView(
                        padding: const EdgeInsets.all(16),
                        children: [
                          NeoCard(
                            color: Neo.cream,
                            child: Row(children: [
                              const Icon(Icons.wifi_tethering_rounded, color: Neo.orange, size: 18),
                              const SizedBox(width: 10),
                              Text('${senderList.length} sender terdaftar',
                                  style: const TextStyle(color: Neo.black, fontSize: 13, fontWeight: FontWeight.w700)),
                              const Spacer(),
                              const NeoChip(label: 'LIVE', color: Neo.cyan),
                            ]),
                          ),
                          const SizedBox(height: 14),
                          ...senderList.asMap().entries.map((entry) {
                            final sender = Map<String, dynamic>.from(entry.value);
                            final name = sender['sessionName'] ?? 'WhatsApp Sender';
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: NeoCard(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 50, height: 50,
                                          decoration: BoxDecoration(
                                            color: Neo.cyan,
                                            borderRadius: BorderRadius.circular(12),
                                            border: Border.all(color: Neo.black, width: 3),
                                          ),
                                          child: const Icon(FontAwesomeIcons.whatsapp, color: Neo.white, size: 24),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(name,
                                                  style: const TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w800)),
                                              const SizedBox(height: 3),
                                              const Row(children: [
                                                Icon(Icons.circle, color: Neo.cyan, size: 6),
                                                SizedBox(width: 6),
                                                Text('Connected',
                                                    style: TextStyle(color: Neo.cyan, fontSize: 12, fontWeight: FontWeight.w600)),
                                              ]),
                                            ],
                                          ),
                                        ),
                                        const NeoChip(label: 'ACTIVE', color: Neo.cyan),
                                      ],
                                    ),
                                    const SizedBox(height: 14),
                                    Container(height: 2, color: Neo.black),
                                    const SizedBox(height: 12),
                                    Row(children: [
                                      Expanded(
                                        child: NeoButton(
                                          label: 'REFRESH',
                                          icon: Icons.refresh_rounded,
                                          color: Neo.cream,
                                          height: 40,
                                          onPressed: _fetchSenders,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: NeoButton(
                                          label: 'HAPUS',
                                          icon: Icons.delete_outline_rounded,
                                          color: Neo.red,
                                          textColor: Neo.white,
                                          height: 40,
                                          onPressed: () async {
                                            final confirm = await showDialog<bool>(
                                              context: context,
                                              builder: (ctx) => Dialog(
                                                backgroundColor: Colors.transparent,
                                                child: NeoCard(
                                                  child: Column(
                                                    mainAxisSize: MainAxisSize.min,
                                                    children: [
                                                      Container(
                                                        width: 50, height: 50,
                                                        decoration: BoxDecoration(
                                                          color: Neo.red,
                                                          borderRadius: BorderRadius.circular(Neo.radiusM),
                                                          border: Border.all(color: Neo.black, width: 3),
                                                        ),
                                                        child: const Icon(Icons.delete_forever_rounded, color: Neo.white, size: 24),
                                                      ),
                                                      const SizedBox(height: 14),
                                                      const Text('Hapus Sender?',
                                                          style: TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w900)),
                                                      const SizedBox(height: 8),
                                                      Text("Sender '$name' akan dihapus permanen.",
                                                          textAlign: TextAlign.center,
                                                          style: const TextStyle(color: Neo.textMuted, fontSize: 13)),
                                                      const SizedBox(height: 20),
                                                      Row(children: [
                                                        Expanded(child: NeoButton(label: 'BATAL', color: Neo.cream,
                                                            onPressed: () => Navigator.pop(ctx, false))),
                                                        const SizedBox(width: 10),
                                                        Expanded(child: NeoButton(label: 'HAPUS', color: Neo.red,
                                                            textColor: Neo.white,
                                                            onPressed: () => Navigator.pop(ctx, true))),
                                                      ]),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            );
                                            if (confirm == true) _deleteSender(sender['id']);
                                          },
                                        ),
                                      ),
                                    ]),
                                  ],
                                ),
                              ),
                            );
                          }),
                        ],
                      ),
                    ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Neo.yellow,
        onPressed: _showAddSenderDialog,
        shape: const CircleBorder(
          side: BorderSide(color: Neo.black, width: 3),
        ),
        child: const Icon(Icons.add_rounded, color: Neo.black, size: 28),
      ),
    );
  }
}
