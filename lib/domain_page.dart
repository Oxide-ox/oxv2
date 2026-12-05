import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'theme/neo.dart';

class DomainOsintPage extends StatefulWidget {
  const DomainOsintPage({super.key});

  @override
  State<DomainOsintPage> createState() => _DomainOsintPageState();
}

class _DomainOsintPageState extends State<DomainOsintPage> {
  final _domainCtrl = TextEditingController();
  bool _isLoading = false;
  Map<String, dynamic>? _dnsData;
  List<dynamic>? _subdomainsData;
  String? _error;

  @override
  void dispose() {
    _domainCtrl.dispose();
    super.dispose();
  }

  Future<void> _checkDomain() async {
    final domain = _domainCtrl.text.trim();
    if (domain.isEmpty) {
      setState(() { _error = 'Domain tidak boleh kosong.'; _dnsData = null; _subdomainsData = null; });
      return;
    }
    setState(() { _isLoading = true; _error = null; _dnsData = null; _subdomainsData = null; });

    try {
      final dns = await _fetchDns(domain);
      final subdos = await _fetchSubdomains(domain);
      if (dns != null || subdos != null) {
        setState(() { _dnsData = dns; _subdomainsData = subdos; });
      } else {
        setState(() => _error = 'Gagal mengambil data domain.');
      }
    } catch (e) {
      setState(() => _error = 'Koneksi error: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<Map<String, dynamic>?> _fetchDns(String domain) async {
    final res = await http.get(Uri.parse('https://api.siputzx.my.id/api/tools/dns?domain=$domain'));
    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j['status'] == true ? j['data'] : null;
    }
    return null;
  }

  Future<List<dynamic>?> _fetchSubdomains(String domain) async {
    final res = await http.get(Uri.parse('https://api.siputzx.my.id/api/tools/subdomains?domain=$domain'));
    if (res.statusCode == 200) {
      final j = jsonDecode(res.body);
      return j['status'] == true ? j['data'] : null;
    }
    return null;
  }

  void _copy(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('$label disalin'),
      backgroundColor: Neo.black,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Neo.yellow, width: 2),
      ),
    ));
  }

  List<_RecordEntry> _parseRecords() {
    final entries = <_RecordEntry>[];
    if (_dnsData == null) return entries;

    final domain = _dnsData!['unicodeDomain']?.toString();
    if (domain != null) entries.add(_RecordEntry('Domain', domain, copyable: true));
    final pun = _dnsData!['punycodeDomain']?.toString();
    if (pun != null && pun != domain) entries.add(_RecordEntry('Punycode', pun, copyable: true));

    final records = _dnsData!['records'] as Map<String, dynamic>?;
    if (records == null) return entries;

    final nsAnswer = records['ns']?['response']?['answer'] as List?;
    if (nsAnswer != null) {
      for (final r in nsAnswer) {
        final v = r['record']?['target']?.toString();
        if (v != null) entries.add(_RecordEntry('NS', v, tag: 'NS', copyable: true));
      }
    }

    final aAnswer = records['a']?['response']?['answer'] as List?;
    if (aAnswer != null) {
      for (final r in aAnswer) {
        final v = r['record']?['data']?.toString();
        if (v != null) entries.add(_RecordEntry('A Record', v, tag: 'A', copyable: true));
      }
    }

    final soaAnswer = records['soa']?['response']?['answer'] as List?;
    if (soaAnswer != null && soaAnswer.isNotEmpty) {
      final soa = soaAnswer.first['record'];
      if (soa != null) {
        final soaFields = {
          'Primary NS': soa['host'],
          'Admin Email': soa['admin'],
          'Serial': soa['serial'],
          'Refresh': soa['refresh'],
          'Retry': soa['retry'],
          'Expire': soa['expire'],
          'Min TTL': soa['minimum'],
        };
        soaFields.forEach((k, v) {
          if (v != null) entries.add(_RecordEntry(k, v.toString(),
              tag: 'SOA', copyable: k == 'Primary NS' || k == 'Admin Email'));
        });
      }
    }

    final serverIp = records['a']?['query']?['server']?['ip']?.toString();
    if (serverIp != null) entries.add(_RecordEntry('DNS Server IP', serverIp, tag: 'SRV', copyable: true));

    final loc = records['a']?['query']?['server']?['location'];
    if (loc != null) {
      entries.add(_RecordEntry('Lokasi Server', 'Lat: ${loc['lat']}, Lon: ${loc['lon']}', tag: 'GEO'));
    }

    return entries;
  }

  List<String> _parseSubdomains() {
    if (_subdomainsData == null) return [];
    return _subdomainsData!
        .map((e) => e.toString().split('\n').last.trim())
        .where((s) => s.isNotEmpty && !s.startsWith('*'))
        .toSet().toList()..sort();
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
        title: const Text('DOMAIN OSINT',
            style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: NeoCard(
              child: Column(
                children: [
                  NeoInput(
                    controller: _domainCtrl,
                    hint: 'contoh: nullxteam.fun',
                    prefixIcon: Icons.language_rounded,
                  ),
                  const SizedBox(height: 14),
                  NeoButton(
                    label: _isLoading ? 'MEMINDAI...' : 'CEK DOMAIN',
                    icon: _isLoading ? Icons.hourglass_top_rounded : Icons.travel_explore_rounded,
                    color: Neo.blue,
                    textColor: Neo.white,
                    onPressed: _isLoading ? null : _checkDomain,
                  ),
                ],
              ),
            ),
          ),

          if (_error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: NeoCard(
                color: Neo.red,
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, color: Neo.white, size: 18),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_error!,
                        style: const TextStyle(color: Neo.white, fontSize: 13, fontWeight: FontWeight.w600))),
                  ],
                ),
              ),
            ),

          if (_isLoading)
            const Expanded(
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(color: Neo.black),
                    SizedBox(height: 16),
                    Text('Memindai domain...', style: TextStyle(color: Neo.textMuted, fontSize: 13)),
                  ],
                ),
              ),
            ),

          if ((_dnsData != null || _subdomainsData != null) && !_isLoading)
            Expanded(
              child: _buildResults(),
            ),
        ],
      ),
    );
  }

  Widget _buildResults() {
    final records = _parseRecords();
    final subdomains = _parseSubdomains();

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
      children: [
        NeoCard(
          color: Neo.cream,
          child: Row(children: [
            const Icon(Icons.check_circle_rounded, color: Neo.cyan, size: 16),
            const SizedBox(width: 8),
            Expanded(
              child: Text(_domainCtrl.text.trim(),
                  style: const TextStyle(color: Neo.black, fontSize: 13, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis),
            ),
            const SizedBox(width: 8),
            NeoChip(label: '${records.length} DNS', color: Neo.blue),
            const SizedBox(width: 6),
            NeoChip(label: '${subdomains.length} Sub', color: Neo.purple),
          ]),
        ),
        const SizedBox(height: 16),

        if (records.isNotEmpty) ...[
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.dns_rounded, color: Neo.blue, size: 18),
                  SizedBox(width: 8),
                  Text('DNS RECORDS',
                      style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ]),
                const SizedBox(height: 4),
                Text('${records.length} entri ditemukan',
                    style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
                const SizedBox(height: 14),
                ...records.map((entry) => _buildRecordRow(entry)),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],

        if (subdomains.isNotEmpty)
          NeoCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(children: [
                  Icon(Icons.account_tree_rounded, color: Neo.purple, size: 18),
                  SizedBox(width: 8),
                  Text('SUBDOMAINS',
                      style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900, letterSpacing: 1)),
                ]),
                const SizedBox(height: 4),
                Text('${subdomains.length} subdomain ditemukan',
                    style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
                const SizedBox(height: 14),
                ...subdomains.map((sub) => _buildSubdomainRow(sub)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildRecordRow(_RecordEntry entry) {
    Color tagColor;
    switch (entry.tag) {
      case 'NS':  tagColor = Neo.orange; break;
      case 'A':   tagColor = Neo.cyan; break;
      case 'SOA': tagColor = Neo.blue; break;
      case 'SRV': tagColor = Neo.purple; break;
      case 'GEO': tagColor = Neo.lime; break;
      default:    tagColor = Neo.textMuted;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: NeoCard(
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
                Row(children: [
                  Text(entry.label,
                      style: const TextStyle(color: Neo.textMuted, fontSize: 11, fontWeight: FontWeight.w600)),
                  if (entry.tag != null) ...[
                    const SizedBox(width: 6),
                    NeoChip(label: entry.tag!, color: tagColor),
                  ],
                ]),
                const SizedBox(height: 4),
                Text(entry.value,
                    style: const TextStyle(color: Neo.black, fontSize: 12, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          if (entry.copyable)
            GestureDetector(
              onTap: () => _copy(entry.value, entry.label),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Neo.white,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: Neo.black, width: 2),
                ),
                child: const Icon(Icons.copy_rounded, color: Neo.black, size: 12),
              ),
            ),
        ],
      ),
    ),
  );
  }

  Widget _buildSubdomainRow(String subdomain) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: NeoCard(
        color: Neo.cream,
        flat: true,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Row(children: [
        Container(
          width: 6, height: 6,
          decoration: const BoxDecoration(shape: BoxShape.circle, color: Neo.purple),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(subdomain,
              style: const TextStyle(color: Neo.black, fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        GestureDetector(
          onTap: () => _copy(subdomain, 'Subdomain'),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Neo.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Neo.black, width: 2),
            ),
            child: const Icon(Icons.copy_rounded, color: Neo.black, size: 12),
          ),
        ),
      ]),
    ),
  );
  }
}

class _RecordEntry {
  final String label;
  final String value;
  final String? tag;
  final bool copyable;

  const _RecordEntry(this.label, this.value, {this.tag, this.copyable = false});
}
