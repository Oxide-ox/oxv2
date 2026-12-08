import 'api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'theme/neo.dart';

class AdminPage extends StatefulWidget {
  final String sessionKey;

  const AdminPage({super.key, required this.sessionKey});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  late String sessionKey;
  List<dynamic> fullUserList = [];
  List<dynamic> filteredList = [];

  final List<String> roleOptions = ['developer', 'team', 'staf','owner', 'vip', 'reseller', 'member'];
  String selectedRole = 'member';

  int currentPage = 1;
  int itemsPerPage = 25;

  final deleteController = TextEditingController();
  final createUsernameController = TextEditingController();
  final createPasswordController = TextEditingController();
  final createDayController = TextEditingController();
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
        _alert('Error', data['message'] ?? 'Tidak diizinkan.', isError: true);
      }
    } catch (_) {
      _alert('Koneksi Gagal', 'Tidak dapat menghubungi server.', isError: true);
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
    if (username.isEmpty) { _alert('Perhatian', 'Masukkan username yang ingin dihapus.', isError: true); return; }
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse('http://lann-china.pteroq.biz.id:2996/deleteUser?key=$sessionKey&username=$username'));
      final data = jsonDecode(res.body);
      if (data['deleted'] == true) {
        _alert('Berhasil', "User '${data['user']['username']}' telah dihapus.");
        deleteController.clear();
        _fetchUsers();
      } else {
        _alert('Gagal', data['message'] ?? 'Gagal menghapus user.', isError: true);
      }
    } catch (_) {
      _alert('Error', 'Tidak dapat menghubungi server.', isError: true);
    }
    setState(() => isLoading = false);
  }

  Future<void> _createAccount() async {
    final username = createUsernameController.text.trim();
    final password = createPasswordController.text.trim();
    final day = createDayController.text.trim();
    if (username.isEmpty || password.isEmpty || day.isEmpty) {
      _alert('Perhatian', 'Semua field wajib diisi.', isError: true); return;
    }
    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          'http://lann-china.pteroq.biz.id:2996/userAdd?key=$sessionKey&username=$username&password=$password&day=$day&role=$newUserRole'));
      final data = jsonDecode(res.body);
      if (data['created'] == true) {
        _alert('Sukses', "Akun '${data['user']['username']}' berhasil dibuat.");
        createUsernameController.clear();
        createPasswordController.clear();
        createDayController.clear();
        setState(() => newUserRole = 'member');
        _fetchUsers();
      } else {
        _alert('Gagal', data['message'] ?? 'Gagal membuat akun.', isError: true);
      }
    } catch (_) {
      _alert('Error', 'Gagal menghubungi server.', isError: true);
    }
    setState(() => isLoading = false);
  }

  void _alert(String title, String message, {bool isError = false}) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeoCard(
          borderColor: isError ? Neo.red : Neo.blue,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50, height: 50,
                decoration: BoxDecoration(
                  color: isError ? Neo.red : Neo.blue,
                  borderRadius: BorderRadius.circular(Neo.radiusM),
                  border: Border.all(color: Neo.black, width: 3),
                ),
                child: Icon(
                  isError ? Icons.warning_amber_rounded : Icons.check_circle_outline,
                  color: Neo.white, size: 26,
                ),
              ),
              const SizedBox(height: 14),
              Text(title,
                  style: const TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text(message, textAlign: TextAlign.center,
                  style: const TextStyle(color: Neo.textMuted, fontSize: 14, height: 1.5)),
              const SizedBox(height: 20),
              NeoButton(label: 'OK', color: Neo.yellow, onPressed: () => Navigator.pop(ctx)),
            ],
          ),
        ),
      ),
    );
  }

  Future<bool?> _confirmDelete(String username) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: NeoCard(
          borderColor: Neo.red,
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
                child: const Icon(Icons.delete_outline_rounded, color: Neo.white, size: 26),
              ),
              const SizedBox(height: 14),
              const Text('Hapus User',
                  style: TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(height: 8),
              Text("Yakin ingin menghapus '$username'?",
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Neo.textMuted, fontSize: 14)),
              const SizedBox(height: 20),
              Row(children: [
                Expanded(child: NeoButton(label: 'BATAL', color: Neo.cream, onPressed: () => Navigator.pop(ctx, false))),
                const SizedBox(width: 10),
                Expanded(child: NeoButton(label: 'HAPUS', color: Neo.red, textColor: Neo.white,
                    onPressed: () => Navigator.pop(ctx, true))),
              ]),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final totalAll = fullUserList.length;
    final totalReseller = fullUserList.where((u) => u['role'] == 'reseller').length;
    final totalMember = fullUserList.where((u) => u['role'] == 'member').length;

    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Neo.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('ADMIN DASHBOARD',
            style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.refresh_rounded, color: Neo.black), onPressed: _fetchUsers),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(preferredSize: const Size.fromHeight(3), child: Container(color: Neo.black, height: 3)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Expanded(child: NeoCard(color: Neo.blue, child: Column(children: [
                const Icon(Icons.people_outline_rounded, color: Neo.white, size: 18),
                const SizedBox(height: 6),
                Text('$totalAll', style: const TextStyle(color: Neo.white, fontSize: 22, fontWeight: FontWeight.w900)),
                const Text('Total User', style: TextStyle(color: Neo.white, fontSize: 10)),
              ]))),
              const SizedBox(width: 10),
              Expanded(child: NeoCard(color: Neo.cyan, child: Column(children: [
                const Icon(Icons.storefront_outlined, color: Neo.white, size: 18),
                const SizedBox(height: 6),
                Text('$totalReseller', style: const TextStyle(color: Neo.white, fontSize: 22, fontWeight: FontWeight.w900)),
                const Text('Reseller', style: TextStyle(color: Neo.white, fontSize: 10)),
              ]))),
              const SizedBox(width: 10),
              Expanded(child: NeoCard(color: Neo.purple, child: Column(children: [
                const Icon(Icons.person_outline_rounded, color: Neo.white, size: 18),
                const SizedBox(height: 6),
                Text('$totalMember', style: const TextStyle(color: Neo.white, fontSize: 22, fontWeight: FontWeight.w900)),
                const Text('Member', style: TextStyle(color: Neo.white, fontSize: 10)),
              ]))),
            ]),
            const SizedBox(height: 20),

            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.person_remove_rounded, color: Neo.red, size: 18),
                  SizedBox(width: 8),
                  Text('HAPUS USER', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 14),
                NeoInput(controller: deleteController, hint: 'Username Target', prefixIcon: Icons.person_rounded),
                const SizedBox(height: 12),
                NeoButton(label: 'HAPUS AKUN', icon: Icons.delete_outline_rounded,
                    color: Neo.red, textColor: Neo.white, onPressed: _deleteUser),
              ]),
            ),

            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.person_add_rounded, color: Neo.cyan, size: 18),
                  SizedBox(width: 8),
                  Text('BUAT AKUN BARU', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                ]),
                const SizedBox(height: 14),
                NeoInput(controller: createUsernameController, hint: 'Username', prefixIcon: Icons.person_rounded),
                const SizedBox(height: 12),
                NeoInput(controller: createPasswordController, hint: 'Password', prefixIcon: Icons.lock_rounded, obscureText: true),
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
                NeoButton(label: 'BUAT AKUN', icon: Icons.add_rounded,
                    color: Neo.cyan, textColor: Neo.white, onPressed: _createAccount),
              ]),
            ),

            NeoCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Row(children: [
                  Icon(Icons.people_rounded, color: Neo.purple, size: 18),
                  SizedBox(width: 8),
                  Text('USER MANAGEMENT', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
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
                const SizedBox(height: 14),
                if (isLoading)
                  const Center(child: CircularProgressIndicator(color: Neo.black))
                else if (filteredList.isEmpty)
                  const Center(child: Text('Tidak ada data', style: TextStyle(color: Neo.textMuted)))
                else ...[
                  ..._getCurrentPageData().asMap().entries.map((entry) {
                    final user = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: NeoCard(
                        padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          Container(
                            width: 40, height: 40,
                            decoration: BoxDecoration(
                              color: Neo.yellow,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Neo.black, width: 2),
                            ),
                            child: Center(
                              child: Text(
                                (user['username'] as String).substring(0, 1).toUpperCase(),
                                style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w900, fontSize: 16),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(user['username'],
                                    style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w800, fontSize: 14)),
                                const SizedBox(height: 3),
                                Row(children: [
                                  NeoChip(label: user['role'].toString().toUpperCase(), color: Neo.yellow),
                                  const SizedBox(width: 8),
                                  Text("Exp: ${user['expiredDate']}",
                                      style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
                                ]),
                                Text("Parent: ${user['parent'] ?? 'SYSTEM'}",
                                    style: const TextStyle(color: Neo.textMuted, fontSize: 10)),
                              ],
                            ),
                          ),
                          GestureDetector(
                            onTap: () async {
                              final confirm = await _confirmDelete(user['username']);
                              if (confirm == true) {
                                deleteController.text = user['username'];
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
                              child: const Icon(Icons.delete_outline_rounded, color: Neo.white, size: 16),
                            ),
                          ),
                        ],
                      ),
                      ),
                    );
                  }),
                  if (totalPages > 1) ...[
                    const SizedBox(height: 12),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          if (currentPage > 1)
                            GestureDetector(
                              onTap: () => setState(() => currentPage--),
                              child: Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(color: Neo.cream, borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Neo.black, width: 2)),
                                child: const Icon(Icons.chevron_left, color: Neo.black, size: 18),
                              ),
                            ),
                          const SizedBox(width: 6),
                          ...List.generate(totalPages, (i) {
                            final page = i + 1;
                            final active = page == currentPage;
                            return Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 3),
                              child: GestureDetector(
                                onTap: () => setState(() => currentPage = page),
                                child: Container(
                                  width: 36, height: 36,
                                  decoration: BoxDecoration(
                                    color: active ? Neo.black : Neo.cream,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Neo.black, width: 2),
                                  ),
                                  child: Center(
                                    child: Text('$page',
                                        style: TextStyle(color: active ? Neo.white : Neo.black,
                                            fontWeight: FontWeight.w700, fontSize: 13)),
                                  ),
                                ),
                              ),
                            );
                          }),
                          const SizedBox(width: 6),
                          if (currentPage < totalPages)
                            GestureDetector(
                              onTap: () => setState(() => currentPage++),
                              child: Container(
                                width: 36, height: 36,
                                decoration: BoxDecoration(color: Neo.cream, borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Neo.black, width: 2)),
                                child: const Icon(Icons.chevron_right, color: Neo.black, size: 18),
                              ),
                            ),
                        ],
                      ),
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
