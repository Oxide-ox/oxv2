import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'api.dart';

const _roleOrder = ['member','reseller','vip','admin','partner','moderator','owner','assisten','ceo','developer'];
const _rolePrices = <String, Map<String, int>>{
  'member': {'reseller':10000,'vip':20000,'admin':40000,'partner':55000,'moderator':75000,'owner':115000,'assisten':125000,'ceo':145000,'developer':175000},
  'reseller': {'vip':10000,'admin':20000,'partner':45000,'moderator':65000,'owner':95000,'assisten':125000,'ceo':150000,'developer':165000},
  'vip': {'admin':25000,'partner':35000,'moderator':60000,'owner':90000,'assisten':110000,'ceo':140000,'developer':160000},
  'admin': {'partner':20000,'moderator':40000,'owner':70000,'assisten':90000,'ceo':110000,'developer':140000},
  'partner': {'moderator':15000,'owner':45000,'assisten':65000,'ceo':85000,'developer':115000},
  'moderator': {'owner':25000,'assisten':45000,'ceo':65000,'developer':95000},
  'owner': {'assisten':15000,'ceo':35000,'developer':65000},
  'assisten': {'ceo':15000,'developer':45000},
  'ceo': {'developer':25000},
};
String _label(String role) => role == 'assisten' ? 'ASSISTEN' : role.toUpperCase();
String _rupiah(int value) => 'Rp${value.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (_) => '.')}';

class RoleUpgradePage extends StatefulWidget {
  final String username, role, sessionKey;
  const RoleUpgradePage({super.key, required this.username, required this.role, required this.sessionKey});
  @override State<RoleUpgradePage> createState() => _RoleUpgradePageState();
}
class _RoleUpgradePageState extends State<RoleUpgradePage> {
  final ImagePicker _picker = ImagePicker();
  String? _selectedRole;
  File? _proof;
  bool _sending = false;
  String? _status;
  String get _currentRole => _roleOrder.contains(widget.role.toLowerCase()) ? widget.role.toLowerCase() : 'member';
  Future<void> _pickProof() async {
    final x = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 78, maxWidth: 1600);
    if (x != null && mounted) setState(() => _proof = File(x.path));
  }
  Future<void> _submit() async {
    final target = _selectedRole;
    if (target == null || _proof == null) { setState(() => _status = 'Pilih role tujuan dan upload bukti transfer dulu.'); return; }
    setState(() { _sending = true; _status = null; });
    try {
      final bytes = await _proof!.readAsBytes();
      final uri = Uri.parse('${ApiConfig.baseUrl}/role-upgrade');
      final response = await http.post(uri, headers: {'Content-Type':'application/json'}, body: jsonEncode({
        'key': widget.sessionKey, 'username': widget.username, 'targetRole': target,
        'proof': base64Encode(bytes),
      })).timeout(const Duration(seconds: 40));
      final data = jsonDecode(response.body);
      if (response.statusCode >= 200 && response.statusCode < 300 && data['ok'] == true) {
        setState(() { _status = 'Permintaan terkirim ke OWNER. Role berubah setelah disetujui.'; _proof = null; _selectedRole = null; });
      } else { setState(() => _status = data['error']?.toString() ?? 'Gagal mengirim permintaan.'); }
    } catch (_) { setState(() => _status = 'Tidak dapat menghubungi server. Coba lagi.'); }
    finally { if (mounted) setState(() => _sending = false); }
  }
  @override Widget build(BuildContext context) {
    final options = _rolePrices[_currentRole] ?? <String,int>{};
    return Scaffold(backgroundColor: const Color(0xFFF6F7FB), appBar: AppBar(title: const Text('UP ROLE'), backgroundColor: const Color(0xFFFF8A24), foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ROLE KAMU SAAT INI', style: TextStyle(fontSize: 12, color: Colors.black54)), const SizedBox(height: 5), Text(_label(_currentRole), style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8), const Text('Pilih role saat ini untuk melihat pilihan upgrade yang tersedia. Role hanya naik setelah OWNER menyetujui pembayaran.', style: TextStyle(color: Colors.black87)),
        ])), const SizedBox(height: 14),
        const Text('PILIH ROLE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 8),
        ..._roleOrder.map((r) {
          final current = r == _currentRole; final highest = r == 'developer';
          return Card(
            color: current ? const Color(0xFFFFE6CF) : Colors.white,
            child: ListTile(
              leading: Icon(
                highest ? Icons.workspace_premium : Icons.shield,
                color: highest ? Colors.deepPurple : const Color(0xFFE87918),
              ),
              title: Text(_label(r), style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(
                current
                    ? 'ROLE KAMU'
                    : highest
                        ? 'ROLE TERTINGGI • TIDAK BISA DIPILIH'
                        : 'Lihat opsi upgrade di role ini',
              ),
              trailing: current
                  ? const Icon(Icons.check_circle, color: Colors.green)
                  : highest
                      ? const Icon(Icons.lock, color: Colors.grey)
                      : null,
              onTap: current ? () => setState(() => _status = null) : null,
            ),
          );
        }),
        const SizedBox(height: 14), const Text('PILIH TUJUAN UPGRADE', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 8),
        if (options.isEmpty) const Text('Role ini tidak memiliki opsi upgrade.'),
        ...options.entries.map(
          (e) => Card(
            color: Colors.white,
            child: RadioListTile<String>(
              value: e.key,
              groupValue: _selectedRole,
              onChanged: (v) => setState(() => _selectedRole = v),
              title: Text(
                '${_label(_currentRole)} UP ${_label(e.key)}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              secondary: Text(
                _rupiah(e.value),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFE87918),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 14), Container(padding: const EdgeInsets.all(16), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PEMBAYARAN', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16)), const SizedBox(height: 12),
          const Text('QRIS', style: TextStyle(fontWeight: FontWeight.w800)), const SizedBox(height: 8), ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network('https://files.catbox.moe/6bf5y4.jpg', height: 210, fit: BoxFit.contain, errorBuilder: (_,__,___) => const Text('QRIS tidak dapat dimuat. Pastikan URL masih aktif.'))),
          const SizedBox(height: 12), const Text('DANA: 089675368971', style: TextStyle(fontWeight: FontWeight.w800)), const Text('Atas nama: M/H'), const SizedBox(height: 14),
          OutlinedButton.icon(onPressed: _sending ? null : _pickProof, icon: const Icon(Icons.upload_file), label: Text(_proof == null ? 'UPLOAD BUKTI TRANSFER' : 'GANTI BUKTI TRANSFER')),
          if (_proof != null) Padding(padding: const EdgeInsets.only(top: 8), child: ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(_proof!, height: 180, fit: BoxFit.contain))),
          const SizedBox(height: 12), SizedBox(width: double.infinity, child: ElevatedButton.icon(onPressed: _sending ? null : _submit, icon: _sending ? const SizedBox(width: 16,height:16,child:CircularProgressIndicator(strokeWidth:2,color:Colors.white)) : const Icon(Icons.send), label: Text(_sending ? 'MENGIRIM...' : 'KONFIRMASI PEMBAYARAN'), style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFE87918), foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 14)))),
          if (_status != null) Padding(padding: const EdgeInsets.only(top: 12), child: Text(_status!, style: TextStyle(color: _status!.startsWith('Permintaan') ? Colors.green : Colors.red, fontWeight: FontWeight.w600))),
        ])),
      ]));
  }
}
