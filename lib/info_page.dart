import 'api.dart';
import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'theme/neo.dart';

class InfoPage extends StatefulWidget {
  final String sessionKey;

  const InfoPage({super.key, required this.sessionKey});

  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  Map<String, dynamic>? serverInfo;
  bool isLoading = true;

  bool isApiOnline = false;
  int apiPingMs = 0;
  Color apiStatusColor = Neo.textMuted;
  String apiStatusText = "Checking...";
  Timer? _pingTimer;

  int? _expandedIndex;

  @override
  void initState() {
    super.initState();
    _fetchServerInfo();
    _startApiPingLoop();
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    super.dispose();
  }

  Future<void> _fetchServerInfo() async {
    try {
      final res = await http.get(
        Uri.parse('http://lann-china.pteroq.biz.id:2996/getServerInfo?key=${widget.sessionKey}'),
      );
      if (res.statusCode == 200) {
        setState(() { serverInfo = jsonDecode(res.body); isLoading = false; });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
    }
  }

  void _startApiPingLoop() {
    _checkApiPing();
    _pingTimer = Timer.periodic(const Duration(seconds: 5), (_) => _checkApiPing());
  }

  Future<void> _checkApiPing() async {
    final start = DateTime.now();
    try {
      final res = await http.get(
        Uri.parse('http://lann-china.pteroq.biz.id:2996/ping?key=${widget.sessionKey}'),
      ).timeout(const Duration(seconds: 3));

      final end = DateTime.now();
      final duration = end.difference(start).inMilliseconds;

      if (res.statusCode == 200) {
        setState(() {
          isApiOnline = true;
          apiPingMs = duration;
          if (duration < 200) apiStatusColor = Neo.cyan;
          else if (duration < 500) apiStatusColor = Neo.orange;
          else apiStatusColor = Neo.red;
          apiStatusText = "SYS.ONLINE :: ${duration}ms";
        });
      } else {
        throw Exception("Failed");
      }
    } catch (e) {
      setState(() {
        isApiOnline = false;
        apiPingMs = 0;
        apiStatusColor = Neo.red;
        apiStatusText = "SYS.OFFLINE";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Neo.bg,
        appBar: AppBar(
          backgroundColor: Neo.white,
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text("INFO", style: TextStyle(color: Neo.black, fontWeight: FontWeight.w900)),
          bottom: PreferredSize(preferredSize: const Size.fromHeight(3), child: Container(color: Neo.black, height: 3)),
        ),
        body: const Center(child: CircularProgressIndicator(color: Neo.black)),
      );
    }

    final List<Map<String, dynamic>> rulesList = [
      {
        "icon": Icons.swap_horiz_outlined,
        "code": "001",
        "title": "NO ACCOUNT BARTERING",
        "desc": "Akun eksklusif DarkVerse tidak boleh ditukar dengan barang, jasa, atau akun lain dalam bentuk apa pun.",
        "penalty": "Akun akan DIHAPUS permanen tanpa kompensasi.",
      },
      {
        "icon": Icons.person_off_outlined,
        "code": "002",
        "title": "STRICTLY PERSONAL USE",
        "desc": "Setiap akun terenkripsi untuk satu pengguna dan hanya boleh diakses oleh pemilik perangkat yang mendaftar.",
        "penalty": "Deteksi multi-device akan memicu suspend otomatis.",
      },
      {
        "icon": Icons.money_off_outlined,
        "code": "003",
        "title": "RESELLING PROHIBITED",
        "desc": "Member reguler dilarang memperjualbelikan akun.",
        "penalty": "Hak akses dicabut sepenuhnya.",
      },
      {
        "icon": Icons.timer_off_outlined,
        "code": "004",
        "title": "ILLEGAL DURATION SALES",
        "desc": "Sangat dilarang membagi atau menjual akses eceran.",
        "penalty": "Akun langsung di-terminate.",
      },
      {
        "icon": Icons.trending_down_outlined,
        "code": "005",
        "title": "PRICE DUMPING BAN",
        "desc": "Dilarang keras merusak standar harga pasar.",
        "penalty": "Sanksi berupa pembekuan akun reseller.",
      },
    ];

    return Scaffold(
      backgroundColor: Neo.bg,
      appBar: AppBar(
        backgroundColor: Neo.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        centerTitle: false,
        titleSpacing: 16,
        title: Row(
          children: [
            Container(
              width: 10, height: 10,
              decoration: BoxDecoration(
                color: apiStatusColor,
                shape: BoxShape.circle,
                border: Border.all(color: Neo.black, width: 2),
              ),
            ),
            const SizedBox(width: 12),
            const Text(
              "EULA & SYSTEM INFO",
              style: TextStyle(color: Neo.black, fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 1.5),
            ),
          ],
        ),
        bottom: PreferredSize(preferredSize: const Size.fromHeight(3), child: Container(color: Neo.black, height: 3)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NeoCard(
              color: isApiOnline ? Neo.cyan : Neo.red,
              child: Row(children: [
                Icon(isApiOnline ? Icons.check_circle_rounded : Icons.error_rounded,
                    color: Neo.white, size: 18),
                const SizedBox(width: 10),
                Text(apiStatusText.toUpperCase(),
                    style: const TextStyle(color: Neo.white, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 1)),
              ]),
            ),
            const SizedBox(height: 20),

            const Row(children: [
              NeoChip(label: "USER PROTOCOLS", icon: Icons.gavel_rounded),
            ]),
            const SizedBox(height: 14),

            ...rulesList.asMap().entries.map((entry) {
              final int index = entry.key;
              final rule = entry.value;
              final bool isExpanded = _expandedIndex == index;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: GestureDetector(
                  onTap: () => setState(() => _expandedIndex = isExpanded ? null : index),
                  child: NeoCard(
                    borderColor: isExpanded ? Neo.pink : Neo.black,
                    color: isExpanded ? Neo.cream : Neo.white,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(
                                color: Neo.yellow,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: Neo.black, width: 2),
                              ),
                              child: Icon(rule['icon'] as IconData, color: Neo.black, size: 20),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(children: [
                                    NeoChip(label: rule['code'] as String, color: Neo.orange),
                                    const Spacer(),
                                    AnimatedRotation(
                                      turns: isExpanded ? 0.5 : 0,
                                      duration: const Duration(milliseconds: 250),
                                      child: const Icon(Icons.expand_more_rounded, color: Neo.black, size: 20),
                                    ),
                                  ]),
                                  const SizedBox(height: 6),
                                  Text(rule['title'] as String,
                                      style: const TextStyle(color: Neo.black, fontWeight: FontWeight.w900, fontSize: 13)),
                                  const SizedBox(height: 4),
                                  Text(rule['desc'] as String,
                                      style: const TextStyle(color: Neo.textMuted, fontSize: 12, height: 1.5)),
                                ],
                              ),
                            ),
                          ],
                        ),

                        AnimatedCrossFade(
                          duration: const Duration(milliseconds: 250),
                          crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                          firstChild: const SizedBox.shrink(),
                          secondChild: Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: NeoCard(
                              color: Neo.cream,
                              flat: true,
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(Icons.warning_amber_rounded, color: Neo.red, size: 16),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text("SANKSI",
                                            style: TextStyle(color: Neo.red, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1)),
                                        const SizedBox(height: 4),
                                        Text(rule['penalty'] as String,
                                            style: const TextStyle(color: Neo.textMuted, fontSize: 12, height: 1.5)),
                                      ],
                                    ),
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
            }).toList(),

            const SizedBox(height: 20),

            Center(
              child: Column(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: Neo.yellow,
                      borderRadius: BorderRadius.circular(Neo.radiusM),
                      border: Border.all(color: Neo.black, width: 3),
                    ),
                    child: const Icon(Icons.shield_outlined, color: Neo.black, size: 22),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    "Dengan menggunakan aplikasi ini, pengguna dianggap telah menyetujui seluruh peraturan di atas.",
                    style: TextStyle(color: Neo.textMuted, fontSize: 11, fontStyle: FontStyle.italic, height: 1.6),
                    textAlign: TextAlign.center,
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
