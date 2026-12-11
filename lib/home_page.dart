// home_page.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'api.dart';
import 'theme/neo.dart';

// ✅ IMPORT FILE LAYOUT BUG YANG UDAH DIPISAH
import 'bug_orbit.dart';
import 'bug_geser.dart';
import 'bug_scroll.dart';
import 'bug_simple.dart';

final baseUrl = Api.api

Color _roleColor(String role) {
  switch (role.toLowerCase()) {
    case 'developer': return Neo.purple;
    case 'team':      return Neo.blue;
    case 'staff':     return Neo.blue;
    case 'owner':     return Neo.orange;
    case 'admin':     return Neo.cyan;
    case 'vip':       return Neo.pink;
    case 'reseller':  return Neo.cyan;
    case 'member':    return Neo.textMuted;
    default:          return Neo.black;
  }
}

class HomePage extends StatefulWidget {
  final String username;
  final String password;
  final String sessionKey;
  final List<Map<String, dynamic>> listBug;
  final String role;
  final String expiredDate;

  const HomePage({
    super.key,
    required this.username,
    required this.password,
    required this.sessionKey,
    required this.listBug,
    required this.role,
    required this.expiredDate,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with TickerProviderStateMixin {
  final targetCtrl = TextEditingController();

  String selectedBugId = '';
  String _bugMode = 'number';
  String _senderType = 'private';
  bool _isSending = false;
  String? _responseMsg;

  List<String> _globalSenders = [];
  bool _isLoadingSenders = false;

  // ─── State buat Tampilan Bug ───
  String _activeLayout = 'Simple';
  static const String _layoutPrefsKey = 'saved_bug_layout';

  late AnimationController _entranceCtrl;
  late Animation<double> _entrance;

  late VideoPlayerController _videoCtrl;
  ChewieController? _chewieCtrl;
  bool _videoReady = false;
  bool _videoError = false;

  bool get canAccessGlobalSender {
    final r = widget.role.toLowerCase();
    return r == 'developer' || r == 'team' || r == 'owner' || r == 'staff' || r == 'admin' || r == 'reseller' || r == 'vip';
  }

  @override
  void initState() {
    super.initState();
    if (widget.listBug.isNotEmpty) selectedBugId = widget.listBug[0]['bug_id'];

    _entranceCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 700));
    _entrance = CurvedAnimation(parent: _entranceCtrl, curve: Curves.easeOutCubic);

    _entranceCtrl.forward();
    _initVideo();
    _loadGlobalSenders();
    _checkFirstTimeLayout();
  }

  Future<void> _checkFirstTimeLayout() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_layoutPrefsKey);

    if (saved == null) {
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        _showLayoutPicker(isFirstTime: true);
      }
    } else {
      if (mounted) {
        setState(() => _activeLayout = saved);
      }
    }
  }

  Future<void> _showLayoutPicker({bool isFirstTime = false}) async {
    final options = [
      {'label': 'Orbit', 'icon': Icons.rotate_right_rounded},
      {'label': 'Geser', 'icon': Icons.swipe_rounded},
      {'label': 'Scroll', 'icon': Icons.swap_vert_rounded},
      {'label': 'Simple', 'icon': Icons.minimize_rounded},
    ];

    final result = await showGeneralDialog<String>(
      context: context,
      barrierDismissible: !isFirstTime,
      barrierLabel: '',
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 250),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: child,
      ),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 20),
        child: NeoCard(
          color: Neo.white,
          borderColor: Neo.yellow,
          shadowOffset: 8,
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Neo.yellow,
                  border: Border.all(color: Neo.black, width: 3),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: Neo.black, size: 24),
              ),
              const SizedBox(height: 16),
              const Text(
                'PILIH TAMPILAN BUG',
                style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              Text(
                isFirstTime
                    ? 'Pilih gaya tampilan daftar bug yang kamu mau. Bisa diganti kapan aja.'
                    : 'Ganti tampilan bug lu di sini.',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Neo.textMuted, fontSize: 12, height: 1.4),
              ),
              const SizedBox(height: 20),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                alignment: WrapAlignment.center,
                children: options.map((opt) {
                  final isSelected = _activeLayout == opt['label'];
                  return GestureDetector(
                    onTap: () => Navigator.pop(ctx, opt['label']),
                    child: Container(
                      width: 120,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      decoration: BoxDecoration(
                        color: isSelected ? Neo.yellow : Neo.cream,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Neo.black, width: isSelected ? 3 : 2),
                        boxShadow: isSelected ? [const BoxShadow(color: Neo.black, offset: Offset(3, 3))] : [],
                      ),
                      child: Column(
                        children: [
                          Icon(opt['icon'] as IconData, color: Neo.black, size: 28),
                          const SizedBox(height: 8),
                          Text(
                            opt['label'] as String,
                            style: const TextStyle(color: Neo.black, fontSize: 13, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
              if (!isFirstTime) ...[
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('BATAL', style: TextStyle(color: Neo.textMuted, fontWeight: FontWeight.bold)),
                ),
              ]
            ],
          ),
        ),
      ),
    );

    if (result != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_layoutPrefsKey, result);
      if (mounted) setState(() => _activeLayout = result);
    }
  }

  @override
  void dispose() {
    _entranceCtrl.dispose();
    targetCtrl.dispose();
    _videoCtrl.dispose();
    _chewieCtrl?.dispose();
    super.dispose();
  }

  void _initVideo() {
    try {
      // ✅ MENGGUNAKAN ASSET LOKAL
      _videoCtrl = VideoPlayerController.asset('assets/videos/banner.mp4');
      
      // ✅ TIMEOUT DINAIKIN JADI 15 DETIK BIAR GAK CEPET NYERAH
      _videoCtrl.initialize().timeout(const Duration(seconds: 15)).then((_) {
        if (!mounted) return;
        
        // ✅ SUARA DINYALAIN (VOLUME 100%)
        _videoCtrl.setVolume(1.0);
        
        setState(() {
          _chewieCtrl = ChewieController(
            videoPlayerController: _videoCtrl,
            autoPlay: true,
            looping: true,
            showControls: false, // Tetep false biar tombol mute/pause gak muncul
          );
          _videoReady = true;
        });
      }).catchError((error) {
        // Kalau video gagal dimuat atau timeout
        if (mounted) {
          setState(() {
            _videoError = true;
            _videoReady = false;
          });
        }
        print("ERROR VIDEO: $error");
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _videoError = true;
          _videoReady = false;
        });
      }
    }
  }

  Future<void> _loadGlobalSenders() async {
    setState(() => _isLoadingSenders = true);
    try {
      final res = await http.get(Uri.parse(
        '$baseUrl/getActiveSenders?key=${widget.sessionKey}',
      )).timeout(const Duration(seconds: 10));

      final data = jsonDecode(res.body);
      if (data['valid'] == true && data['senders'] != null) {
        if (mounted) setState(() => _globalSenders = List<String>.from(data['senders']));
      } else {
        if (mounted) setState(() => _globalSenders = []);
      }
    } catch (_) {
      if (mounted) setState(() => _globalSenders = []);
    } finally {
      if (mounted) setState(() => _isLoadingSenders = false);
    }
  }

  Future<void> _sendBug() async {
    final rawInput = targetCtrl.text.trim();
    final key = widget.sessionKey;

    if (_bugMode == 'number') {
      if (formatPhone(rawInput) == null) {
        _showAlert('Nomor Tidak Valid', 'Gunakan format internasional.\nContoh: +62812xxxxxxxx');
        return;
      }
    } else {
      if (!isValidGroupLink(rawInput)) {
        _showAlert('Link Tidak Valid',
            'Masukkan link grup WhatsApp yang valid.\nContoh: https://chat.whatsapp.com/XXX');
        return;
      }
    }

    if (_senderType == 'global' && !canAccessGlobalSender) {
      _showAlert('Akses Ditolak', 'Sender Global hanya untuk Developer, All_Akses, Owner & VIP!');
      return;
    }

    if (selectedBugId.isEmpty) {
      _showAlert('Pilih Bug', 'Silakan pilih bug terlebih dahulu.');
      return;
    }

    setState(() {
      _isSending = true;
      _responseMsg = null;
    });

    try {
      final encodedTarget = Uri.encodeComponent(rawInput);
      final url = Uri.parse(
        '$baseUrl/sendBug'
        '?key=$key'
        '&target=$encodedTarget'
        '&bug=$selectedBugId'
        '${_senderType == 'global' ? '&senderMode=global' : ''}',
      );

      final res = await http.get(url).timeout(const Duration(seconds: 15));
      final data = jsonDecode(res.body);

      if (data['valid'] == false) {
        _setResponse('error', 'Session key tidak valid. Silakan login ulang.');
      } else if (data['cooldown'] == true) {
        final wait = data['wait'] ?? 0;
        _setResponse('warning', 'Cooldown aktif! Tunggu $wait detik lagi.');
      } else if (data['sended'] == true) {
        final label = _bugMode == 'group' ? 'grup target' : rawInput;
        final role = data['role'] ?? widget.role;
        _setResponse('success', 'Bug berhasil dikirim ke $label! [$role]');
        targetCtrl.clear();
      } else {
        _setResponse('error', 'Gagal mengirim. Server sedang maintenance.');
      }
    } on Exception catch (e) {
      if (e.toString().contains('TimeoutException')) {
        _setResponse('error', 'Request timeout. Periksa koneksi internet.');
      } else {
        _setResponse('error', 'Koneksi error. Periksa jaringan dan coba lagi.');
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _setResponse(String type, String msg) {
    if (!mounted) return;
    setState(() => _responseMsg = '$type|$msg');
  }

  String? formatPhone(String s) {
    final c = s.replaceAll(RegExp(r'[^\d+]'), '');
    return (c.startsWith('+') && c.length >= 8) ? c : null;
  }

  bool isValidGroupLink(String s) =>
      s.startsWith('https://') && s.contains('chat.whatsapp.com');

  void _showAlert(String title, String msg) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 250),
      transitionBuilder: (_, anim, __, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: child,
      ),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: NeoCard(
          color: Neo.white,
          borderColor: Neo.orange,
          shadowOffset: 8,
          padding: const EdgeInsets.all(26),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Neo.orange,
                border: Border.all(color: Neo.black, width: 3),
              ),
              child: const Icon(Icons.warning_amber_rounded, color: Neo.white, size: 26),
            ),
            const SizedBox(height: 14),
            Text(
              title.toUpperCase(),
              style: const TextStyle(color: Neo.black, fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 0.8),
            ),
            const SizedBox(height: 8),
            Text(msg, textAlign: TextAlign.center,
                style: const TextStyle(color: Neo.textMuted, fontSize: 13, height: 1.5)),
            const SizedBox(height: 22),
            NeoButton(label: 'OK', color: Neo.orange, textColor: Neo.white, onPressed: () => Navigator.pop(ctx)),
          ]),
        ),
      ),
    );
  }

  // ─── Build ────────────────────────────────────────────────────────────────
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
              color: Neo.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Neo.black, width: 2.5),
              boxShadow: Neo.shadow(offset: 3),
            ),
            child: const Icon(Icons.arrow_back_rounded, color: Neo.black, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'BUG SENDER',
          style: TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1.2),
        ),
        actions: [
          GestureDetector(
            onTap: () => _showLayoutPicker(isFirstTime: false),
            child: Container(
              margin: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: Neo.yellow,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Neo.black, width: 2),
                boxShadow: const [BoxShadow(color: Neo.black, offset: Offset(2, 2))],
              ),
              child: Row(
                children: [
                  const Icon(Icons.dashboard_customize_rounded, color: Neo.black, size: 14),
                  const SizedBox(width: 6),
                  Text(_activeLayout, style: const TextStyle(color: Neo.black, fontSize: 11, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: FadeTransition(
          opacity: _entrance,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 40),
            child: Column(children: [
              _buildProfileCard(),
              const SizedBox(height: 16),
              _buildVideoCard(),
              const SizedBox(height: 20),
              _buildModeToggle(),
              const SizedBox(height: 16),
              _buildTargetInput(),
              const SizedBox(height: 14),
              _buildBugSelector(),
              const SizedBox(height: 14),
              _buildSenderCard(),
              const SizedBox(height: 28),
              _buildSendButton(),
              const SizedBox(height: 12),
              if (_responseMsg != null) _buildResultBanner(),
            ]),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    final rColor = _roleColor(widget.role);
    return NeoCard(
      borderColor: rColor,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            color: rColor,
            shape: BoxShape.circle,
            border: Border.all(color: Neo.black, width: 3),
          ),
          child: Icon(Icons.person_rounded, color: Neo.white, size: 26),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(widget.username, style: const TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            Row(children: [
              NeoChip(label: widget.role.toUpperCase(), color: rColor),
              const SizedBox(width: 8),
              Text('Exp: ${widget.expiredDate}', style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
            ]),
          ]),
        ),
        NeoChip(label: 'LIVE', color: Neo.cyan),
      ]),
    );
  }

  Widget _buildVideoCard() {
    return NeoCard(
      padding: EdgeInsets.zero,
      child: _videoError 
          ? Container(
              height: 180, 
              alignment: Alignment.center,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.broken_image_rounded, color: Neo.textMuted, size: 30),
                  const SizedBox(height: 8),
                  const Text('Video gagal dimuat', style: TextStyle(color: Neo.textMuted, fontSize: 12, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: () {
                      setState(() { _videoError = false; _videoReady = false; });
                      _initVideo();
                    },
                    child: const Text('Coba Lagi', style: TextStyle(color: Neo.orange, fontWeight: FontWeight.bold)),
                  )
                ],
              ),
            )
          : _videoReady && _chewieCtrl != null
              ? AspectRatio(aspectRatio: _videoCtrl.value.aspectRatio, child: Chewie(controller: _chewieCtrl!))
              : const SizedBox(height: 180, child: Center(child: _DotsLoader())),
    );
  }

  Widget _buildModeToggle() {
    return NeoCard(
      padding: const EdgeInsets.all(4),
      child: Row(children: [
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() { _bugMode = 'number'; targetCtrl.clear(); }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: _bugMode == 'number' ? Neo.yellow : Neo.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Neo.black, width: 2),
                boxShadow: _bugMode == 'number' ? Neo.shadow(offset: 3) : [],
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.phone_android_rounded, size: 16, color: _bugMode == 'number' ? Neo.black : Neo.textMuted),
                const SizedBox(width: 7),
                Text('Bug Nomor', style: TextStyle(
                    color: _bugMode == 'number' ? Neo.black : Neo.textMuted,
                    fontSize: 13, fontWeight: _bugMode == 'number' ? FontWeight.w800 : FontWeight.w500)),
              ]),
            ),
          ),
        ),
        const SizedBox(width: 4),
        Expanded(
          child: GestureDetector(
            onTap: () => setState(() { _bugMode = 'group'; targetCtrl.clear(); }),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: _bugMode == 'group' ? Neo.yellow : Neo.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Neo.black, width: 2),
                boxShadow: _bugMode == 'group' ? Neo.shadow(offset: 3) : [],
              ),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(Icons.group_rounded, size: 16, color: _bugMode == 'group' ? Neo.black : Neo.textMuted),
                const SizedBox(width: 7),
                Text('Bug Group', style: TextStyle(
                    color: _bugMode == 'group' ? Neo.black : Neo.textMuted,
                    fontSize: 13, fontWeight: _bugMode == 'group' ? FontWeight.w800 : FontWeight.w500)),
              ]),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _buildTargetInput() {
    return NeoCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Neo.black, width: 2))),
          child: Row(children: [
            Icon(_bugMode == 'number' ? Icons.phone_android_rounded : Icons.link_rounded, color: Neo.black, size: 15),
            const SizedBox(width: 8),
            Text(
              _bugMode == 'number' ? 'NOMOR TARGET' : 'LINK GRUP WHATSAPP',
              style: const TextStyle(color: Neo.black, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: NeoInput(
            controller: targetCtrl,
            hint: _bugMode == 'number' ? 'Contoh: +62812xxxxxxxx' : 'Contoh: https://chat.whatsapp.com/...',
            keyboardType: _bugMode == 'number' ? TextInputType.phone : TextInputType.url,
            prefixIcon: _bugMode == 'number' ? Icons.phone_android_rounded : Icons.link_rounded,
          ),
        ),
      ]),
    );
  }

  Widget _buildBugSelector() {
    return NeoCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Neo.black, width: 2))),
          child: Row(children: [
            const Icon(Icons.bug_report_rounded, color: Neo.black, size: 15),
            const SizedBox(width: 8),
            const Text('PILIH BUG', style: TextStyle(color: Neo.black, fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
            const Spacer(),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: Neo.cyan.withOpacity(0.3), borderRadius: BorderRadius.circular(4), border: Border.all(color: Neo.black, width: 1.5)),
              child: Text(_activeLayout, style: const TextStyle(color: Neo.black, fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: _activeLayout == 'Simple'
              ? BugSimpleLayout(
                  listBug: widget.listBug,
                  selectedBugId: selectedBugId,
                  onSelectBug: (id) => setState(() => selectedBugId = id),
                )
              : _activeLayout == 'Scroll'
                  ? BugScrollLayout(
                      listBug: widget.listBug,
                      selectedBugId: selectedBugId,
                      onSelectBug: (id) => setState(() => selectedBugId = id),
                    )
                  : _activeLayout == 'Geser'
                      ? BugGeserLayout(
                          listBug: widget.listBug,
                          selectedBugId: selectedBugId,
                          onSelectBug: (id) => setState(() => selectedBugId = id),
                        )
                      : BugOrbitLayout(
                          listBug: widget.listBug,
                          selectedBugId: selectedBugId,
                          onSelectBug: (id) => setState(() => selectedBugId = id),
                        ),
        ),
      ]),
    );
  }

  Widget _buildSenderCard() {
    return NeoCard(
      padding: EdgeInsets.zero,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Neo.black, width: 2))),
          child: Row(children: [
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: Neo.orange,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Neo.black, width: 2),
              ),
              child: const Icon(FontAwesomeIcons.server, color: Neo.white, size: 14),
            ),
            const SizedBox(width: 12),
            const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Sender Type', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
              Text('Pilih sumber nomor pengirim', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
            ]),
            const Spacer(),
            GestureDetector(
              onTap: _loadGlobalSenders,
              child: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: Neo.cream,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Neo.black, width: 2),
                ),
                child: _isLoadingSenders
                    ? const Padding(padding: EdgeInsets.all(7),
                        child: CircularProgressIndicator(strokeWidth: 2, color: Neo.black))
                    : const Icon(Icons.refresh_rounded, color: Neo.black, size: 16),
              ),
            ),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.all(14),
          child: Row(children: [
            Expanded(child: _SenderOption(
              icon: FontAwesomeIcons.globe,
              label: 'Global',
              sublabel: _isLoadingSenders ? 'Loading...' : '${_globalSenders.length} sender',
              selected: _senderType == 'global',
              locked: !canAccessGlobalSender,
              onTap: () {
                if (!canAccessGlobalSender) {
                  _showAlert('Akses Ditolak', 'Sender Global hanya untuk Developer, All_Akses, Owner & VIP!');
                  return;
                }
                setState(() => _senderType = 'global');
                _loadGlobalSenders();
              },
            )),
            const SizedBox(width: 10),
            Expanded(child: _SenderOption(
              icon: FontAwesomeIcons.userShield,
              label: 'Private',
              sublabel: 'Session lu sendiri',
              selected: _senderType == 'private',
              locked: false,
              onTap: () => setState(() => _senderType = 'private'),
            )),
          ]),
        ),
        if (_senderType == 'global' && _globalSenders.isNotEmpty)
          Container(
            margin: const EdgeInsets.fromLTRB(14, 0, 14, 14),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Neo.cream,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Neo.black, width: 2),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                const Icon(Icons.format_list_bulleted_rounded, color: Neo.black, size: 13),
                const SizedBox(width: 6),
                Text('${_globalSenders.length} sender aktif',
                    style: const TextStyle(color: Neo.black, fontSize: 11, fontWeight: FontWeight.w700)),
              ]),
              const SizedBox(height: 8),
              ...(_globalSenders.take(3).map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Row(children: [
                  Container(width: 5, height: 5,
                      decoration: const BoxDecoration(shape: BoxShape.circle, color: Neo.cyan)),
                  const SizedBox(width: 8),
                  Text(s, style: const TextStyle(color: Neo.orange, fontSize: 11, fontFamily: 'monospace')),
                ]),
              ))),
              if (_globalSenders.length > 3)
                Text('+ ${_globalSenders.length - 3} lainnya...',
                    style: const TextStyle(color: Neo.textMuted, fontSize: 10)),
            ]),
          ),
      ]),
    );
  }

  Widget _buildSendButton() {
    return NeoButton(
      label: _isSending ? 'Mengirim Bug...' : 'KIRIM BUG ATTACK',
      icon: _isSending ? null : Icons.rocket_launch_rounded,
      color: _isSending ? Neo.cream : Neo.orange,
      textColor: _isSending ? Neo.textMuted : Neo.white,
      onPressed: _isSending ? null : _sendBug,
    );
  }

  Widget _buildResultBanner() {
    if (_responseMsg == null) return const SizedBox();
    final parts = _responseMsg!.split('|');
    final type = parts[0];
    final msg = parts.length > 1 ? parts[1] : '';

    Color color;
    IconData icon;
    switch (type) {
      case 'success':
        color = Neo.cyan;
        icon = Icons.check_circle_rounded;
        break;
      case 'warning':
        color = Neo.orange;
        icon = Icons.warning_rounded;
        break;
      default:
        color = Neo.red;
        icon = Icons.error_rounded;
    }

    return NeoCard(
      color: color.withOpacity(0.08),
      borderColor: color,
      padding: const EdgeInsets.all(16),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color,
            border: Border.all(color: Neo.black, width: 2),
          ),
          child: Icon(icon, color: Neo.white, size: 18),
        ),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(
            type == 'success' ? 'BERHASIL' : type == 'warning' ? 'PERINGATAN' : 'GAGAL',
            style: TextStyle(color: color, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 0.8),
          ),
          const SizedBox(height: 3),
          Text(msg, style: const TextStyle(color: Neo.textMuted, fontSize: 12, height: 1.4)),
        ])),
        GestureDetector(
          onTap: () => setState(() => _responseMsg = null),
          child: const Icon(Icons.close_rounded, color: Neo.textMuted, size: 16),
        ),
      ]),
    );
  }
}

// ─── Widgets ──────────────────────────────────────────────────────────────────
class _SenderOption extends StatefulWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  const _SenderOption({
    required this.icon,
    required this.label,
    required this.sublabel,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  @override
  State<_SenderOption> createState() => _SenderOptionState();
}

class _SenderOptionState extends State<_SenderOption> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          color: widget.selected ? Neo.yellow : Neo.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Neo.black, width: widget.selected ? 3 : 2.5),
          boxShadow: _pressed ? [] : Neo.shadow(offset: widget.selected ? 4 : 3),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Stack(clipBehavior: Clip.none, children: [
            Icon(widget.icon, color: Neo.black, size: 20),
            if (widget.locked)
              Positioned(
                right: -4,
                top: -4,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Neo.orange,
                    border: Border.all(color: Neo.white, width: 1.5),
                  ),
                  child: const Icon(Icons.lock_rounded, color: Neo.white, size: 7),
                ),
              ),
          ]),
          const SizedBox(height: 8),
          Text(widget.label, style: TextStyle(
              color: Neo.black, fontSize: 13, fontWeight: widget.selected ? FontWeight.w800 : FontWeight.w700)),
          const SizedBox(height: 3),
          Text(widget.sublabel, textAlign: TextAlign.center,
              style: const TextStyle(color: Neo.textMuted, fontSize: 10, height: 1.3)),
          if (widget.selected) ...[
            const SizedBox(height: 6),
            Container(
              width: 20,
              height: 3,
              decoration: BoxDecoration(color: Neo.cyan, borderRadius: BorderRadius.circular(2)),
            ),
          ],
        ]),
      ),
    );
  }
}

class _DotsLoader extends StatefulWidget {
  const _DotsLoader();

  @override
  State<_DotsLoader> createState() => _DotsLoaderState();
}

class _DotsLoaderState extends State<_DotsLoader> with SingleTickerProviderStateMixin {
  late AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, __) => Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          final t = ((_c.value - i / 3) % 1.0).clamp(0.0, 1.0);
          final s = (t * 3.14159).abs();
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Transform.scale(
              scale: 0.4 + s * 0.6,
              child: Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(shape: BoxShape.circle, color: Neo.black.withOpacity(0.4 + s * 0.6)),
              ),
            ),
          );
        }),
      ),
    );
  }
}