import 'api.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'theme/neo.dart';

class SellerPage extends StatefulWidget {
  final String keyToken;

  const SellerPage({super.key, required this.keyToken});

  @override
  State<SellerPage> createState() => _SellerPageState();
}

class _SellerPageState extends State<SellerPage> {
  List<dynamic> fullUserList = [];
  List<dynamic> filteredList = [];

  final List<String> roleOptions = ['member'];
  String selectedRole = 'member';

  int currentPage = 1;
  int itemsPerPage = 25;

  final createUsernameController = TextEditingController();
  final createPasswordController = TextEditingController();
  final createDayController = TextEditingController();

  final editUsernameController = TextEditingController();
  final editDayController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    setState(() => isLoading = true);
    try {
      final res = await http.get(
        Uri.parse('http://lann-china.pteroq.biz.id:2996/listUsers?key=${widget.keyToken}'),
      );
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

  Future<void> _createAccount() async {
    final u = createUsernameController.text.trim();
    final p = createPasswordController.text.trim();
    final d = createDayController.text.trim();

    if (u.isEmpty || p.isEmpty || d.isEmpty) {
      _alert("Peringatan", "Semua field wajib diisi.");
      return;
    }

    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          "http://lann-china.pteroq.biz.id:2996/createAccount?key=${widget.keyToken}&newUser=$u&pass=$p&day=$d"));
      final data = jsonDecode(res.body);

      if (data['created'] == true) {
        _alert("Sukses", "Akun berhasil dibuat!");
        createUsernameController.clear();
        createPasswordController.clear();
        createDayController.clear();
        _fetchUsers();
      } else {
        String msg = data['message'] ?? 'Gagal membuat akun.';
        if (data['invalidDay'] == true) msg += " (Max 30 hari untuk Reseller)";
        _alert("Gagal", msg);
      }
    } catch (e) {
      _alert("Error", "Koneksi error: $e");
    }
    setState(() => isLoading = false);
  }

  Future<void> _editUser() async {
    final u = editUsernameController.text.trim();
    final d = editDayController.text.trim();

    if (u.isEmpty || d.isEmpty) {
      _alert("Peringatan", "Semua field wajib diisi.");
      return;
    }

    setState(() => isLoading = true);
    try {
      final res = await http.get(Uri.parse(
          "http://lann-china.pteroq.biz.id:2996/editUser?key=${widget.keyToken}&username=$u&addDays=$d"));
      final data = jsonDecode(res.body);

      if (data['edited'] == true) {
        _alert("Sukses", "Durasi berhasil diperbarui.");
        editUsernameController.clear();
        editDayController.clear();
        _fetchUsers();
      } else {
        _alert("Gagal", data['message'] ?? 'Gagal mengubah durasi.');
      }
    } catch (e) {
      _alert("Error", "Koneksi error: $e");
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
              Row(children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Neo.yellow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Neo.black, width: 2),
                  ),
                  child: const Icon(Icons.info_outline_rounded, color: Neo.black, size: 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title, style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w900, fontSize: 16)),
                ),
              ]),
              const SizedBox(height: 14),
              Text(message, style: const TextStyle(color: Neo.textMuted, fontSize: 13)),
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
        title: const Text(
          'SELLER DASHBOARD',
          style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            NeoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.person_add_rounded, color: Neo.black, size: 18),
                    SizedBox(width: 8),
                    Text('CREATE MEMBER',
                        style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ]),
                  const SizedBox(height: 16),
                  NeoInput(controller: createUsernameController, hint: "Username Baru", prefixIcon: Icons.person_rounded),
                  const SizedBox(height: 12),
                  NeoInput(controller: createPasswordController, hint: "Password", prefixIcon: Icons.lock_rounded),
                  const SizedBox(height: 12),
                  NeoInput(controller: createDayController, hint: "Durasi (Hari) - Maks 30",
                      prefixIcon: Icons.calendar_today_rounded, keyboardType: TextInputType.number),
                  const SizedBox(height: 14),
                  NeoButton(
                    label: isLoading ? 'MEMPROSES...' : 'CREATE ACCOUNT',
                    icon: isLoading ? Icons.hourglass_top_rounded : Icons.add_circle_rounded,
                    color: Neo.cyan,
                    textColor: Neo.white,
                    onPressed: isLoading ? null : _createAccount,
                  ),
                ],
              ),
            ),

            NeoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.access_time_rounded, color: Neo.black, size: 18),
                    SizedBox(width: 8),
                    Text('EXTEND DURATION',
                        style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ]),
                  const SizedBox(height: 16),
                  NeoInput(controller: editUsernameController, hint: "Username Target", prefixIcon: Icons.person_rounded),
                  const SizedBox(height: 12),
                  NeoInput(controller: editDayController, hint: "Tambah Hari - Maks 30",
                      prefixIcon: Icons.calendar_today, keyboardType: TextInputType.number),
                  const SizedBox(height: 14),
                  NeoButton(
                    label: isLoading ? 'MEMPROSES...' : 'ADD DAYS',
                    icon: isLoading ? Icons.hourglass_top_rounded : Icons.timer_rounded,
                    color: Neo.orange,
                    onPressed: isLoading ? null : _editUser,
                  ),
                ],
              ),
            ),

            NeoCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(children: [
                    Icon(Icons.people_rounded, color: Neo.black, size: 18),
                    SizedBox(width: 8),
                    Text('MEMBER LIST',
                        style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                  ]),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Neo.cream,
                      borderRadius: BorderRadius.circular(Neo.radiusM),
                      border: Border.all(color: Neo.black, width: Neo.borderW),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedRole,
                        dropdownColor: Neo.white,
                        style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w700),
                        items: roleOptions.map((role) {
                          return DropdownMenuItem(value: role, child: Text(role.toUpperCase()));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) { selectedRole = val; _filterAndPaginate(); }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  if (isLoading)
                    const Center(child: CircularProgressIndicator(color: Neo.black))
                  else
                    Column(
                      children: [
                        ..._getCurrentPageData().map((u) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: NeoCard(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Neo.yellow,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: Neo.black, width: 2),
                                  ),
                                  child: const Icon(Icons.person_rounded, color: Neo.black, size: 18),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(u['username'],
                                          style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w800, fontSize: 14)),
                                      const SizedBox(height: 3),
                                      Text(
                                        "ROLE: ${u['role'].toString().toUpperCase()} | EXP: ${u['expiredDate']}",
                                        style: const TextStyle(color: Neo.textMuted, fontSize: 11),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )),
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
                                      style: TextStyle(
                                        color: currentPage == page ? Neo.white : Neo.black,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12,
                                      )),
                                ),
                              );
                            }),
                          ),
                        ],
                      ],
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
