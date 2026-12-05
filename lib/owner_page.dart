import 'api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'theme/neo.dart';

class OwnerPage extends StatefulWidget {
  final String sessionKey;
  final String username;

  const OwnerPage({
    super.key,
    required this.sessionKey,
    required this.username,
  });

  @override
  State<OwnerPage> createState() => _OwnerPageState();
}

class _OwnerPageState extends State<OwnerPage> {
  late String sessionKey;
  List<dynamic> fullUserList = [];
  List<dynamic> filteredList = [];

  final List<String> roleOptions = ['developer', 'all_akses', 'owner', 'vip', 'reseller', 'member'];
  String selectedRole = 'member';

  int currentPage = 1;
  int itemsPerPage = 25;

  final createUsernameController = TextEditingController();
  final createPasswordController = TextEditingController();
  final createDayController = TextEditingController();
  final deleteController = TextEditingController();
  final editUsernameController = TextEditingController();
  final editDayController = TextEditingController();

  String newUserRole = 'member';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    sessionKey = widget.sessionKey;
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse('http://lann-china.pteroq.biz.id:2996/listUsers?key=$sessionKey'));
      final data = jsonDecode(res.body);
      if (data['valid'] == true && data['authorized'] == true) {
        fullUserList = data['users'] ?? [];
        _filterAndPaginate();
      } else {
        _alert("Info", data['message'] ?? 'Gagal memuat user.');
      }
    } catch (_) {
      _alert("Error", "Gagal terhubung ke server.");
    }
    setState(() => isLoading = false);
  }

  void _filterAndPaginate() {
    setState(() {
      currentPage = 1;
      filteredList = fullUserList.where((u) => u['role'] == selectedRole).toList();
    });
  }

  List<dynamic> _getCurrentPageData() {
    final start = (currentPage - 1) * itemsPerPage;
    final end = start + itemsPerPage;
    return filteredList.sublist(start, end > filteredList.length ? filteredList.length : end);
  }

  int get totalPages => (filteredList.length / itemsPerPage).ceil();

  Future<void> _deleteUser() async {
    final username = deleteController.text.trim();
    if (username.isEmpty) { _alert("Peringatan", "Masukkan username yang ingin dihapus."); return; }
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse('http://lann-china.pteroq.biz.id:2996/deleteUser?key=$sessionKey&username=$username'));
      final data = jsonDecode(res.body);
      if (data['deleted'] == true) {
        _alert("Sukses", "User berhasil dihapus.");
        deleteController.clear();
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal menghapus user.');
      }
    } catch (_) {
      _alert("Error", "Gagal menghubungi server.");
    }
    setState(() => isLoading = false);
  }

  Future<void> _createAccount() async {
    final u = createUsernameController.text.trim();
    final p = createPasswordController.text.trim();
    final d = createDayController.text.trim();
    if (u.isEmpty || p.isEmpty || d.isEmpty) { _alert("Peringatan", "Semua field wajib diisi."); return; }
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          'http://lann-china.pteroq.biz.id:2996/userAdd?key=$sessionKey&username=$u&password=$p&day=$d&role=$newUserRole'));
      final data = jsonDecode(res.body);
      if (data['created'] == true) {
        _alert("Sukses", "Akun berhasil dibuat sebagai ${newUserRole.toUpperCase()}.");
        createUsernameController.clear();
        createPasswordController.clear();
        createDayController.clear();
        newUserRole = 'member';
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal membuat akun.');
      }
    } catch (_) {
      _alert("Error", "Gagal menghubungi server.");
    }
    setState(() => isLoading = false);
  }

  Future<void> _editUser() async {
    final u = editUsernameController.text.trim();
    final d = editDayController.text.trim();
    if (u.isEmpty || d.isEmpty) { _alert("Peringatan", "Semua field wajib diisi."); return; }
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse('http://lann-china.pteroq.biz.id:2996/editUser?key=$sessionKey&username=$u&addDays=$d'));
      final data = jsonDecode(res.body);
      if (data['edited'] == true) {
        _alert("Sukses", "Durasi berhasil diperbarui.");
        editUsernameController.clear();
        editDayController.clear();
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal mengubah durasi.');
      }
    } catch (_) {
      _alert("Error", "Gagal menghubungi server.");
    }
    setState(() => isLoading = false);
  }

  void _alert(String title, String message) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeoCard(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: Neo.yellow,
                  borderRadius: BorderRadius.circular(Neo.radiusM),
                  border: Border.all(color: Neo.black, width: 3),
                ),
                child: const Icon(Icons.info_outline_rounded, color: Neo.black, size: 24),
              ),
              const SizedBox(height: 14),
              Text(title, style: const TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center,
                  style: const TextStyle(color: Neo.textMuted, fontSize: 14)),
              const SizedBox(height: 20),
              NeoButton(label: 'OK', color: Neo.yellow, onPressed: () => Navigator.pop(context)),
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
        title: const Text('OWNER DASHBOARD',
            style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: Neo.black), onPressed: _fetchUsers),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(3), child: Container(color: Neo.black, height: 3)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.person_remove_rounded, color: Neo.red, size: 18),
                  SizedBox(width: 8),
                  Text('DELETE USER', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 14),
                NeoInput(controller: deleteController, hint: 'Username Target', prefixIcon: Icons.person_rounded),
                const SizedBox(height: 12),
                NeoButton(label: 'DELETE ACCOUNT', icon: Icons.delete_outline_rounded,
                    color: Neo.red, textColor: Neo.white, onPressed: _deleteUser),
              ]),
            ),

            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.person_add_rounded, color: Neo.cyan, size: 18),
                  SizedBox(width: 8),
                  Text('CREATE ACCOUNT', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 14),
                NeoInput(controller: createUsernameController, hint: 'Username', prefixIcon: Icons.person_rounded),
                const SizedBox(height: 12),
                NeoInput(controller: createPasswordController, hint: 'Password', prefixIcon: Icons.lock_rounded),
                const SizedBox(height: 12),
                NeoInput(controller: createDayController, hint: 'Durasi (Hari)',
                    prefixIcon: Icons.calendar_today_rounded, keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Neo.cream,
                    borderRadius: BorderRadius.circular(Neo.radiusM),
                    border: Border.all(color: Neo.black, width: Neo.borderW),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: newUserRole, isExpanded: true,
                      dropdownColor: Neo.white,
                      style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w700),
                      items: roleOptions.map((r) => DropdownMenuItem(value: r, child: Text(r.toUpperCase()))).toList(),
                      onChanged: (v) => setState(() => newUserRole = v ?? 'member'),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                NeoButton(label: 'CREATE ACCOUNT', icon: Icons.add_rounded,
                    color: Neo.cyan, textColor: Neo.white, onPressed: _createAccount),
              ]),
            ),

            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.access_time_rounded, color: Neo.orange, size: 18),
                  SizedBox(width: 8),
                  Text('EXTEND DURATION', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 14),
                NeoInput(controller: editUsernameController, hint: 'Username Target', prefixIcon: Icons.person_rounded),
                const SizedBox(height: 12),
                NeoInput(controller: editDayController, hint: 'Tambah Hari',
                    prefixIcon: Icons.calendar_today, keyboardType: TextInputType.number),
                const SizedBox(height: 12),
                NeoButton(label: 'ADD DAYS', icon: Icons.timer_rounded,
                    color: Neo.orange, onPressed: _editUser),
              ]),
            ),

            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.people_rounded, color: Neo.purple, size: 18),
                  SizedBox(width: 8),
                  Text('USER LIST', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Neo.cream,
                    borderRadius: BorderRadius.circular(Neo.radiusM),
                    border: Border.all(color: Neo.black, width: Neo.borderW),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedRole, isExpanded: true,
                      dropdownColor: Neo.white,
                      style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w700),
                      items: roleOptions.map((r) => DropdownMenuItem(value: r, child: Text(r.toUpperCase()))).toList(),
                      onChanged: (v) { if (v != null) { selectedRole = v; _filterAndPaginate(); } },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                if (isLoading)
                  const Center(child: CircularProgressIndicator(color: Neo.black))
                else ...[
                  ..._getCurrentPageData().map((u) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: NeoCard(
                      padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: Neo.yellow,
                            shape: BoxShape.circle,
                            border: Border.all(color: Neo.black, width: 2),
                          ),
                          child: const Icon(Icons.person_rounded, color: Neo.black),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(u['username'],
                                  style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w800, fontSize: 15)),
                              const SizedBox(height: 3),
                              Text("ROLE: ${u['role'].toString().toUpperCase()} | EXP: ${u['expiredDate']}",
                                  style: const TextStyle(color: Neo.textMuted, fontSize: 12)),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (_) => Dialog(
                                backgroundColor: Colors.transparent,
                                child: NeoCard(
                                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                                    const Text('Hapus user ini?',
                                        style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w800)),
                                    const SizedBox(height: 16),
                                    Row(children: [
                                      Expanded(child: NeoButton(label: 'BATAL', color: Neo.cream,
                                          onPressed: () => Navigator.pop(context, false))),
                                      const SizedBox(width: 10),
                                      Expanded(child: NeoButton(label: 'HAPUS', color: Neo.red, textColor: Neo.white,
                                          onPressed: () => Navigator.pop(context, true))),
                                    ]),
                                  ]),
                                ),
                              ),
                            );
                            if (confirm == true) {
                              deleteController.text = u['username'];
                              _deleteUser();
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Neo.red,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Neo.black, width: 2),
                            ),
                            child: const Icon(Icons.delete_outline, color: Neo.white, size: 16),
                          ),
                        ),
                      ],
                    ),
                  ))),
                  if (totalPages > 1) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: List.generate(totalPages, (index) {
                        final page = index + 1;
                        return GestureDetector(
                          onTap: () => setState(() => currentPage = page),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: currentPage == page ? Neo.black : Neo.cream,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Neo.black, width: 2),
                            ),
                            child: Text("$page",
                                style: TextStyle(color: currentPage == page ? Neo.white : Neo.black,
                                    fontWeight: FontWeight.w700, fontSize: 12)),
                          ),
                        );
                      }),
                    ),
                  ],
                ],
              ]),
            ),
          ],
        ),
      ),
    );
  }
}
