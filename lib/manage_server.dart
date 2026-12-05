import 'api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'theme/neo.dart';

class ManageServerPage extends StatefulWidget {
  final String keyToken;
  const ManageServerPage({super.key, required this.keyToken});

  @override
  State<ManageServerPage> createState() => _ManageServerPageState();
}

class _ManageServerPageState extends State<ManageServerPage> {
  List<Map<String, dynamic>> vpsList = [];
  bool isLoading = false;

  final _hostController = TextEditingController();
  final _userController = TextEditingController();
  final _passController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchVpsList();
  }

  Future<void> _fetchVpsList() async {
    setState(() => isLoading = true);
    final uri = Uri.parse('http://lann-china.pteroq.biz.id:2996/myServer?key=${widget.keyToken}');
    try {
      final res = await http.get(uri);
      final data = jsonDecode(res.body);
      setState(() {
        vpsList = List<Map<String, dynamic>>.from(data);
      });
    } catch (_) {
      _showError("Gagal mengambil data VPS.");
    }
    setState(() => isLoading = false);
  }

  Future<void> _addVps() async {
    final host = _hostController.text.trim();
    final user = _userController.text.trim();
    final pass = _passController.text.trim();

    if (host.isEmpty || user.isEmpty || pass.isEmpty) {
      _showError("Isi semua field terlebih dahulu.");
      return;
    }

    final uri = Uri.parse('http://lann-china.pteroq.biz.id:2996/addServer');
    try {
      final res = await http.post(uri, body: {
        'key': widget.keyToken,
        'host': host,
        'username': user,
        'password': pass,
      });
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        _hostController.clear();
        _userController.clear();
        _passController.clear();
        _fetchVpsList();
      } else {
        _showError(data['error'] ?? 'Gagal menambah VPS');
      }
    } catch (_) {
      _showError("Gagal terhubung ke server.");
    }
  }

  Future<void> _deleteVps(String host) async {
    final uri = Uri.parse('http://lann-china.pteroq.biz.id:2996/delServer');
    try {
      final res = await http.post(uri, body: {
        'key': widget.keyToken,
        'host': host,
      });
      final data = jsonDecode(res.body);
      if (data['success'] == true) {
        _fetchVpsList();
      } else {
        _showError("Gagal menghapus VPS.");
      }
    } catch (_) {
      _showError("Gagal menghubungi server.");
    }
  }

  void _showError(String msg) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: NeoCard(
          color: Neo.white,
          borderColor: Neo.red,
          shadowOffset: 8,
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle, color: Neo.red,
                border: Border.all(color: Neo.black, width: 3),
              ),
              child: const Icon(Icons.error_rounded, color: Neo.white, size: 24),
            ),
            const SizedBox(height: 14),
            const Text('ERROR', style: TextStyle(
                color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 8),
            Text(msg, textAlign: TextAlign.center,
                style: const TextStyle(color: Neo.textMuted, fontSize: 13, height: 1.5)),
            const SizedBox(height: 20),
            NeoButton(label: 'OK', color: Neo.red, textColor: Neo.white,
                onPressed: () => Navigator.pop(context)),
          ]),
        ),
      ),
    );
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: NeoCard(
          color: Neo.white,
          borderColor: Neo.black,
          shadowOffset: 8,
          padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('TAMBAH VPS', style: TextStyle(
                color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
            const SizedBox(height: 16),
            NeoInput(controller: _hostController, hint: 'IP VPS', prefixIcon: Icons.computer_rounded),
            const SizedBox(height: 10),
            NeoInput(controller: _userController, hint: 'Username', prefixIcon: Icons.person_rounded),
            const SizedBox(height: 10),
            NeoInput(controller: _passController, hint: 'Password', prefixIcon: Icons.lock_rounded, obscureText: true),
            const SizedBox(height: 20),
            Row(children: [
              Expanded(child: NeoButton(label: 'BATAL', color: Neo.cream, onPressed: () => Navigator.pop(context))),
              const SizedBox(width: 10),
              Expanded(child: NeoButton(label: 'TAMBAH', color: Neo.cyan, textColor: Neo.black, onPressed: () {
                Navigator.pop(context);
                _addVps();
              })),
            ]),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.bg,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Neo.white, borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Neo.black, width: 2.5),
              boxShadow: Neo.shadow(offset: 3),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Neo.black, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('MY VPS', style: TextStyle(
            color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        actions: [
          GestureDetector(
            onTap: _showAddDialog,
            child: Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Neo.cyan, borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Neo.black, width: 2.5),
                boxShadow: Neo.shadow(offset: 3),
              ),
              child: const Icon(Icons.add_rounded, color: Neo.black, size: 20),
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 3,
              decoration: const BoxDecoration(color: Neo.black),
            ),
            const SizedBox(height: 16),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator(color: Neo.black, strokeWidth: 3))
                  : vpsList.isEmpty
                      ? const Center(
                          child: Text('Belum ada VPS', style: TextStyle(
                              color: Neo.textMuted, fontSize: 14, fontWeight: FontWeight.w600)))
                      : ListView.builder(
                          itemCount: vpsList.length,
                          itemBuilder: (context, index) {
                            final vps = vpsList[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: NeoCard(
                                borderColor: Neo.cyan,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                child: Row(children: [
                                  Container(
                                    width: 40, height: 40,
                                    decoration: BoxDecoration(
                                      color: Neo.cyan, borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Neo.black, width: 2),
                                    ),
                                    child: const Icon(Icons.computer_rounded, color: Neo.black, size: 18),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start, children: [
                                    Text("${vps['host']}", style: const TextStyle(
                                        color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                                    Text("User: ${vps['username']}", style: const TextStyle(
                                        color: Neo.textMuted, fontSize: 11)),
                                  ])),
                                  GestureDetector(
                                    onTap: () => _deleteVps(vps['host']),
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Neo.red, borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Neo.black, width: 2),
                                      ),
                                      child: const Icon(Icons.delete_rounded, color: Neo.white, size: 16),
                                    ),
                                  ),
                                ]),
                              ),
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
