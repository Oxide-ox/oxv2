// dashboard_page.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'theme_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import 'package:web_socket_channel/status.dart' as status;
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:video_player/video_player.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:battery_plus/battery_plus.dart';
import 'theme/neo.dart';
import 'admin_page.dart';
import 'owner_page.dart';
import 'home_page.dart';
import 'seller_page.dart';
import 'change_password_page.dart';
import 'tools_gateway.dart';
import 'login_page.dart';
import 'bug_sender.dart';
import 'contact_page.dart';
import 'profile_page.dart';
import 'riwayat_page.dart';
import 'role_upgrade_page.dart';
import 'info_page.dart';
import 'api.dart';
import 'story_section.dart';

final baseUrl = Api.api;
const Color _neonPurple = Color(0xFF9D00FF);
const Color _gengarBg = Color(0xFF0A0014);
const Color _gengarCard = Color(0xFF160024);
const Color _gengarText = Color(0xFFF0E6FF);
const Color _gengarMuted = Color(0xFF9E8DB8);

Color _roleColor(String role) {
  switch (role.toLowerCase()) {
    case 'developer':
      return Neo.purple;
    case 'team':
      return Neo.blue;
    case 'staff':
      return Neo.blue;
    case 'owner':
      return Neo.orange;
    case 'admin':
      return Neo.cyan;
    case 'reseller':
      return Neo.cyan;
    case 'vip':
      return Neo.pink;
    default:
      return Neo.black;
  }
}

IconData _roleIcon(String role) {
  switch (role.toLowerCase()) {
    case 'developer':
      return Icons.code_rounded;
    case 'team':
      return Icons.verified_user_rounded;
    case 'staff':
      return Icons.workspace_premium_rounded;
    case 'owner':
      return Icons.admin_panel_settings_rounded;
    case 'admin':
      return Icons.storefront_rounded;
    case 'vip':
      return Icons.star_rounded;
    default:
      return Icons.person_rounded;
  }
}

class DashboardPage extends StatefulWidget {
  final String username;
  final String password;
  final String role;
  final String expiredDate;
  final String sessionKey;
  final List<dynamic> listBug;
  final List<dynamic> listDoos;
  final List<dynamic> news;

  const DashboardPage({
    super.key,
    required this.username,
    required this.password,
    required this.role,
    required this.expiredDate,
    required this.listBug,
    required this.listDoos,
    required this.sessionKey,
    required this.news,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage>
    with TickerProviderStateMixin {
  late String sessionKey, username, password, role, expiredDate;
  late List<dynamic> listBug, listDoos;
  late List<dynamic> newsList;

  late WebSocketChannel channel;
  String androidId = 'unknown';

  int _navIndex = 0;
  Widget _body = const SizedBox();
  int onlineUsers = 0;
  int activeConns = 0;

  late AnimationController _pageCtrl;
  late Animation<double> _pageFade;
  late Animation<Offset> _pageSlide;

  final PageController _newsPageCtrl = PageController(viewportFraction: 0.88);
  int _newsPage = 0;

  Timer? _clockTimer;
  DateTime _now = DateTime.now();
  final Battery _battery = Battery();
  int _batteryLevel = 0;
  String _chargingStatus = 'Not Charging';

  @override
  void initState() {
    super.initState();
    sessionKey = widget.sessionKey;
    username = widget.username;
    password = widget.password;
    role = widget.role;
    expiredDate = widget.expiredDate;
    listBug = widget.listBug;
    listDoos = widget.listDoos;
    newsList = widget.news;

    _pageCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 400));
    _pageFade = CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOut);
    _pageSlide = Tween<Offset>(begin: const Offset(0, 0.04), end: Offset.zero)
        .animate(CurvedAnimation(parent: _pageCtrl, curve: Curves.easeOutCubic));

    _body = _newsPage_();

    _initBattery();
    _initAndroidId();

    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _now = DateTime.now());
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _pageCtrl.forward();
    });
  }

  Future<void> _initBattery() async {
    try {
      final lvl = await _battery.batteryLevel;
      if (mounted) setState(() => _batteryLevel = lvl);
      _battery.onBatteryStateChanged.listen((state) {
        if (mounted) {
          setState(() => _chargingStatus = state == BatteryState.charging ? 'Charging' : 'Not Charging');
        }
      });
    } catch (_) {}
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    channel.sink.close(status.goingAway);
    _pageCtrl.dispose();
    _newsPageCtrl.dispose();
    super.dispose();
  }

  Future<void> _initAndroidId() async {
    final info = await DeviceInfoPlugin().androidInfo;
    androidId = info.id;
    _connectWS();
  }

  void _connectWS() {
    channel = WebSocketChannel.connect(Uri.parse('$baseUrl'));
    channel.sink.add(jsonEncode({'type': 'validate', 'key': sessionKey, 'androidId': androidId}));
    channel.sink.add(jsonEncode({'type': 'stats'}));

    channel.stream.listen((event) {
      final data = jsonDecode(event);
      if (data['type'] == 'myInfo' && data['valid'] == false) {
        _handleInvalidSession(
          data['reason'] == 'androidIdMismatch'
              ? 'Akun ini login di perangkat lain.'
              : 'Sesi tidak valid. Silakan login ulang.',
        );
      }
      if (data['type'] == 'stats' && mounted) {
        setState(() {
          onlineUsers = data['onlineUsers'] ?? 0;
          activeConns = data['activeConnections'] ?? 0;
        });
      }
    });
  }

  Future<void> _openUrl(String url) async =>
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);

  void _handleInvalidSession(String message) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    _showSystemDialog(
      title: 'Sesi Berakhir',
      message: message,
      icon: Icons.lock_outline_rounded,
      accent: Neo.red,
      onOk: () => Navigator.of(context)
          .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false),
    );
  }

  void _navigate(Widget page) {
    setState(() => _body = page);
    _pageCtrl.forward(from: 0);
  }

  void _onNavTap(int index) {
    setState(() => _navIndex = index);
    switch (index) {
      case 0:
        _navigate(_newsPage_());
        break;
      case 1:
        _showWhatsAppBottomSheet();
        break;
      case 2:
        _navigate(InfoPage(sessionKey: sessionKey));
        break;
            case 3:
        _navigate(
          ToolsPage(
            sessionKey: sessionKey,
            userRole: role,
            listDoos: [
              for (final item in listDoos)
                if (item is Map) Map.from(item),
            ],
          ),
        );
        break;
      case 4:
        _navigate(const Theme3DPage());
        break;
    }
  }

  void _showWhatsAppBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        return Container(
          decoration: const BoxDecoration(
            color: Neo.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
            border: Border(
              top: BorderSide(color: Neo.black, width: Neo.borderWB),
              left: BorderSide(color: Neo.black, width: Neo.borderWB),
              right: BorderSide(color: Neo.black, width: Neo.borderWB),
            ),
            boxShadow: [BoxShadow(color: Neo.black, offset: Offset(0, -6), blurRadius: 0)],
          ),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Neo.black.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'WHATSAPP TOOLS',
                style: TextStyle(color: Neo.black, fontSize: 15, fontWeight: FontWeight.w900, letterSpacing: 1.2),
              ),
              const SizedBox(height: 14),
              NeoCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Neo.cyan,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Neo.black, width: 2),
                      ),
                      child: const Icon(FontAwesomeIcons.whatsapp, color: Neo.black, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WhatsApp Crash', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                          SizedBox(height: 2),
                          Text('Send payloads & crash codes', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Neo.textMuted),
                  ],
                ),
               onTap: () {
                  Navigator.pop(ctx);
                  _navigate(
                    HomePage(
                      username: username,
                      password: password,
                      listBug: [
                        for (final item in listBug)
                          if (item is Map) Map.from(item),
                      ],
                      role: role,
                      expiredDate: expiredDate,
                      sessionKey: sessionKey,
                    ),
                  );
                },
              ),
              const SizedBox(height: 10),
              NeoCard(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: Neo.yellow,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Neo.black, width: 2),
                      ),
                      child: const Icon(Icons.devices_rounded, color: Neo.black, size: 20),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Manage Sender', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                          SizedBox(height: 2),
                          Text('Pair devices & manage sessions', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                        ],
                      ),
                    ),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Neo.textMuted),
                  ],
                ),
                onTap: () {
                  Navigator.pop(ctx);
                  Navigator.push(
                    context,
                    _slideRoute(BugSenderPage(sessionKey: sessionKey, username: username, role: role)),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _onDrawerNav(int index) {
    Navigator.pop(context);
    switch (index) {
      case 1:
        _navigate(SellerPage(keyToken: sessionKey));
        break;
      case 2:
        _navigate(AdminPage(sessionKey: sessionKey));
        break;
      case 3:
        _navigate(OwnerPage(sessionKey: sessionKey, username: username));
        break;
    }
  }

  void _showSystemDialog({
    required String title,
    required String message,
    required IconData icon,
    required Color accent,
    VoidCallback? onOk,
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierLabel: '',
      barrierColor: Colors.black45,
      transitionDuration: const Duration(milliseconds: 250),
      transitionBuilder: (_, anim, __, child) =>
          ScaleTransition(scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack), child: child),
      pageBuilder: (ctx, _, __) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 28),
        child: NeoCard(
          color: Neo.white,
          borderColor: accent,
          shadowOffset: 8,
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: accent,
                  border: Border.all(color: Neo.black, width: 3),
                ),
                child: Icon(icon, color: Neo.white, size: 26),
              ),
              const SizedBox(height: 16),
              Text(
                title.toUpperCase(),
                style: const TextStyle(color: Neo.black, fontSize: 18, fontWeight: FontWeight.w900, letterSpacing: 1),
              ),
              const SizedBox(height: 8),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Neo.textMuted, fontSize: 13, height: 1.5),
              ),
              const SizedBox(height: 24),
              NeoButton(
                label: 'OK',
                color: accent,
                textColor: Neo.white,
                onPressed: () {
                  Navigator.pop(ctx);
                  onOk?.call();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNeonClockCalendar() {
    const months = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];

    final firstDayOfMonth = DateTime(_now.year, _now.month, 1);
    final daysInMonth = DateUtils.getDaysInMonth(_now.year, _now.month);
    final startWeekday = firstDayOfMonth.weekday;
    final dayNames = ['S', 'S', 'R', 'K', 'J', 'S', 'M'];

    List<Widget> dayWidgets = [];
    for (var day in dayNames) {
      dayWidgets.add(
        Center(
          child: Text(
            day,
            style: TextStyle(color: _neonPurple.withOpacity(0.8), fontSize: 10, fontWeight: FontWeight.bold),
          ),
        ),
      );
    }
    for (int i = 1; i < startWeekday; i++) {
      dayWidgets.add(const SizedBox());
    }
    for (int i = 1; i <= daysInMonth; i++) {
      bool isToday = i == _now.day;
      dayWidgets.add(
        Center(
          child: Container(
            width: 22,
            height: 22,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isToday ? _neonPurple : Colors.transparent,
              shape: BoxShape.circle,
              boxShadow: isToday ? [BoxShadow(color: _neonPurple.withOpacity(0.6), blurRadius: 8)] : [],
            ),
            child: Text(
              '$i',
              style: TextStyle(
                color: isToday ? Colors.white : _gengarMuted,
                fontSize: 10,
                fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _gengarCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _neonPurple.withOpacity(0.5), width: 2),
              boxShadow: [BoxShadow(color: _neonPurple.withOpacity(0.2), blurRadius: 15)],
            ),
            child: Column(
              children: [
                const Text(
                  'JAM REAL-TIME',
                  style: TextStyle(color: _gengarText, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                ),
                const SizedBox(height: 10),
                AspectRatio(
                  aspectRatio: 1,
                  child: CustomPaint(painter: _GengarClockPainter(dateTime: _now)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          flex: 5,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _gengarCard,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _neonPurple.withOpacity(0.5), width: 2),
              boxShadow: [BoxShadow(color: _neonPurple.withOpacity(0.2), blurRadius: 15)],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Icon(Icons.chevron_left, color: _neonPurple, size: 18),
                    Text(
                      '${months[_now.month - 1]} ${_now.year}',
                      style: const TextStyle(color: _gengarText, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                    const Icon(Icons.chevron_right, color: _neonPurple, size: 18),
                  ],
                ),
                const SizedBox(height: 10),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1),
                  itemCount: dayWidgets.length,
                  itemBuilder: (context, index) => dayWidgets[index],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAccountStatsCard() {
    final rColor = _roleColor(role);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: NeoCard(
        color: Colors.transparent,
        borderColor: rColor,
        shadowOffset: 6,
        padding: EdgeInsets.zero,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Neo.radiusM),
          child: Stack(
            children: [
              Positioned.fill(
                child: Image.asset(
                  'assets/images/bg_kartu.jpg',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(color: Neo.white),
                ),
              ),
              Positioned.fill(
                child: Container(color: Neo.white.withOpacity(0.4)),
              ),
              Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: rColor,
                            border: Border.all(color: Neo.black, width: 3),
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/PP.jpg',
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Neo.cream,
                                child: Icon(_roleIcon(role), size: 28, color: Neo.black),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      username,
                                      style: const TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w800),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  NeoChip(label: role.toUpperCase(), color: rColor),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  const Icon(Icons.calendar_today_rounded, color: Neo.textMuted, size: 12),
                                  const SizedBox(width: 6),
                                  Text('Expired: $expiredDate', style: const TextStyle(color: Neo.textMuted, fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(height: 3, margin: const EdgeInsets.symmetric(horizontal: 16), color: Neo.black),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.access_time_rounded, size: 16, color: Neo.black),
                            const SizedBox(width: 6),
                            Text(
                              '${_now.hour.toString().padLeft(2, '0')}:${_now.minute.toString().padLeft(2, '0')}:${_now.second.toString().padLeft(2, '0')}',
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Neo.black),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 14, color: Neo.black),
                            const SizedBox(width: 6),
                            Text(
                              '${_now.day}/${_now.month}/${_now.year}',
                              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Neo.black),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(height: 3, margin: const EdgeInsets.symmetric(horizontal: 16), color: Neo.black),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.battery_charging_full_rounded, color: Neo.black, size: 18),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Battery', style: TextStyle(color: Neo.textMuted, fontSize: 10, fontWeight: FontWeight.w600)),
                                  Text('$_batteryLevel%', style: const TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Container(width: 3, height: 24, color: Neo.black, margin: const EdgeInsets.symmetric(horizontal: 12)),
                        Expanded(
                          child: Row(
                            children: [
                              const Icon(Icons.workspace_premium_rounded, color: Neo.black, size: 18),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Role', style: TextStyle(color: Neo.textMuted, fontSize: 10, fontWeight: FontWeight.w600)),
                                  Text(role.toUpperCase(), style: const TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ],
                          ),
                        ),
                        NeoChip(label: 'LIVE', color: Neo.cyan),
                      ],
                    ),
                  ),
                  Container(height: 3, margin: const EdgeInsets.symmetric(horizontal: 16), color: Neo.black),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      children: [
                        _StatItem(icon: Icons.people_alt_rounded, label: 'Online', value: '$onlineUsers', color: Neo.cyan),
                        Container(width: 3, height: 28, color: Neo.black, margin: const EdgeInsets.symmetric(horizontal: 16)),
                        _StatItem(icon: Icons.wifi_rounded, label: 'Koneksi', value: '$activeConns', color: Neo.blue),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _newsPage_() {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8),
          _buildAccountStatsCard(),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: StorySection(
              username: username,
              sessionKey: sessionKey,
              serverUrl: baseUrl,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: _buildNeonClockCalendar(),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NeoSectionHeader(title: 'Aksi Cepat', icon: Icons.flash_on_rounded, color: Neo.orange),
          ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NeoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Neo.blue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Neo.black, width: 2),
                    ),
                    child: const Icon(FontAwesomeIcons.telegram, color: Neo.white, size: 20),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Info Channel', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                        SizedBox(height: 2),
                        Text('Gabung Oxide-ox Invinity Info Channel', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Neo.textMuted),
                ],
              ),
              onTap: () => _openUrl('https://t.me/informationoxide'),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NeoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Neo.pink,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Neo.black, width: 2),
                    ),
                    child: const Icon(Icons.wifi_tethering_error_rounded, color: Neo.white, size: 20),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Bug Sender', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                        SizedBox(height: 2),
                        Text('Kelola WhatsApp sender aktif', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Neo.textMuted),
                ],
              ),
              onTap: () => Navigator.push(
                context,
                _slideRoute(BugSenderPage(sessionKey: sessionKey, username: username, role: role)),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NeoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Neo.cyan,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Neo.black, width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/pengembang.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.code, color: Neo.black, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Pengembangan', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                        SizedBox(height: 2),
                        Text('@Virzofc', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Neo.textMuted),
                ],
              ),
              onTap: () => _openUrl('https://t.me/Virzofc'),
            ),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NeoCard(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Neo.blue,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Neo.black, width: 2),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.asset(
                        'assets/images/friend.jpg',
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => const Icon(Icons.people, color: Neo.black, size: 20),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Foundwet', style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                        SizedBox(height: 2),
                        Text('@SARXXGANTENG', style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                      ],
                    ),
                  ),
                  const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: Neo.textMuted),
                ],
              ),
              onTap: () => _openUrl('https://t.me/SARXXGANTENG'),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: NeoSectionHeader(
              title: 'Berita Terbaru',
              subtitle: '${newsList.length} artikel',
              icon: Icons.campaign_rounded,
              color: Neo.yellow,
            ),
          ),
          const SizedBox(height: 14),
          if (newsList.isNotEmpty) ...[
            SizedBox(
              height: 210,
              child: PageView.builder(
                controller: _newsPageCtrl,
                onPageChanged: (i) => setState(() => _newsPage = i),
                itemCount: newsList.length,
                itemBuilder: (_, i) {
                  final item = newsList[i];
                  final isActive = i == _newsPage;
                  return AnimatedScale(
                    scale: isActive ? 1.0 : 0.94,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOutCubic,
                    child: _NewsCard(item: item, isActive: isActive),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(newsList.length, (i) {
                final active = i == _newsPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: active ? Neo.black : Neo.cream,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(color: Neo.black, width: 1.5),
                  ),
                );
              }),
            ),
          ],
          const SizedBox(height: 32),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ThemeController.buttonColor,
      builder: (context, _) => Scaffold(
        body: Stack(
          children: [
            Positioned.fill(
              child: Image.asset(
                'assets/images/dhanz_kece.jpg',
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(color: Neo.bg);
                },
              ),
            ),
            Positioned.fill(
              child: Container(
                color: Neo.bg.withOpacity(0.6),
              ),
            ),
            SafeArea(
              child: Column(
                children: [
                  _buildAppBar(),
                  Expanded(
                    child: FadeTransition(
                      opacity: _pageFade,
                      child: SlideTransition(position: _pageSlide, child: _body),
                    ),
                  ),
                  _buildBottomNav(),
                ],
              ),
            ),
          ],
        ),
        drawer: _buildDrawer(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return PreferredSize(
      preferredSize: const Size.fromHeight(68),
      child: Container(
        color: Colors.black,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          children: [
            Builder(
              builder: (ctx) => SizedBox(
                width: 40,
                height: 40,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  onPressed: () => Scaffold.of(ctx).openDrawer(),
                  icon: const Icon(
                    Icons.menu_rounded,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 96),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'WELCOME BACK',
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.fade,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    username,
                    maxLines: 1,
                    softWrap: false,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const Expanded(
              child: Center(
                child: Text(
                  'Oxide-ox',
                  maxLines: 1,
                  softWrap: false,
                  overflow: TextOverflow.fade,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 38,
              height: 38,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.push(context, _slideRoute(const ContactPage())),
                icon: const Icon(
                  Icons.headset_mic_outlined,
                  color: Colors.white,
                  size: 23,
                ),
              ),
            ),
            const SizedBox(width: 4),
            SizedBox(
              width: 38,
              height: 38,
              child: IconButton(
                padding: EdgeInsets.zero,
                onPressed: () => Navigator.push(
                  context,
                  _slideRoute(
                    ProfilePage(
                      username: username,
                      password: password,
                      role: role,
                      expiredDate: expiredDate,
                      sessionKey: sessionKey,
                    ),
                  ),
                ),
                icon: const Icon(
                  Icons.account_circle_outlined,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    final items = [
      _NavItem(icon: Icons.home_rounded, label: 'Beranda'),
      _NavItem(icon: FontAwesomeIcons.whatsapp, label: 'WA Blast'),
      _NavItem(icon: Icons.campaign_rounded, label: 'Info'),
      _NavItem(icon: Icons.tune_rounded, label: 'Menu'),
      _NavItem(icon: Icons.view_in_ar_rounded, label: 'Tema 3D'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Neo.white,
        border: Border(top: BorderSide(color: Neo.black, width: 3)),
        boxShadow: [BoxShadow(color: Neo.black, offset: Offset(0, -4), blurRadius: 0)],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
          child: Row(
            children: items.asMap().entries.map((e) {
              final i = e.key;
              final item = e.value;
              final active = _navIndex == i;
              return Expanded(
                child: _NavButton(icon: item.icon, label: item.label, active: active, onTap: () => _onNavTap(i)),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildDrawer() {
    return Drawer(
      backgroundColor: Neo.white,
      width: MediaQuery.of(context).size.width * 0.78,
      child: Container(
        decoration: const BoxDecoration(color: Neo.white, border: Border(right: BorderSide(color: Neo.black, width: 3))),
        child: Column(
          children: [
            _DrawerHeader(username: username, role: role, expiredDate: expiredDate),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                children: [
                  if (role == 'reseller')
                    _DrawerItem(icon: Icons.storefront_rounded, label: 'Seller Page', onTap: () => _onDrawerNav(1)),
                  if (['developer', 'all_akses', 'owner', 'admin'].contains(role))
                    _DrawerItem(icon: Icons.admin_panel_settings_rounded, label: 'Admin Page', onTap: () => _onDrawerNav(2)),
                  if (['developer', 'all_akses', 'owner'].contains(role))
                    _DrawerItem(icon: Icons.workspace_premium_rounded, label: 'Owner Page', onTap: () => _onDrawerNav(3)),
                  _DrawerItem(
                    icon: Icons.upgrade_rounded,
                    label: 'UP ROLE',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        _slideRoute(RoleUpgradePage(username: username, role: role, sessionKey: sessionKey)),
                      );
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.history_rounded,
                    label: 'Riwayat Aktivitas',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(context, _slideRoute(RiwayatPage(sessionKey: sessionKey, role: role)));
                    },
                  ),
                  _DrawerItem(
                    icon: Icons.lock_outline_rounded,
                    label: 'Ganti Password',
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.push(
                        context,
                        _slideRoute(ChangePasswordPage(username: username, sessionKey: sessionKey)),
                      );
                    },
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
              child: _DrawerItem(
                icon: Icons.logout_rounded,
                label: 'Keluar',
                isDestructive: true,
                onTap: () async {
                  Navigator.pop(context);
                  final prefs = await SharedPreferences.getInstance();
                  await prefs.clear();
                  if (!mounted) return;
                  Navigator.of(context)
                      .pushAndRemoveUntil(MaterialPageRoute(builder: (_) => const LoginPage()), (_) => false);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({required this.icon, required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: color, size: 16),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value, style: TextStyle(color: color, fontSize: 15, fontWeight: FontWeight.w900)),
            Text(label, style: const TextStyle(color: Neo.textMuted, fontSize: 10)),
          ],
        ),
      ],
    );
  }
}

class _NewsCard extends StatelessWidget {
  final dynamic item;
  final bool isActive;
  const _NewsCard({required this.item, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: Neo.white,
      borderColor: isActive ? Neo.black : Neo.black.withOpacity(0.3),
      shadowOffset: isActive ? 6 : 3,
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Neo.radiusM),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (item['image'] != null && item['image'].toString().isNotEmpty) NewsMedia(url: item['image']),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xCC000000), Colors.transparent],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: [0.0, 0.7],
                ),
              ),
            ),
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NeoChip(label: 'NEWS', color: Neo.yellow),
                  const SizedBox(height: 6),
                  Text(
                    item['title'] ?? 'No Title',
                    style: const TextStyle(color: Neo.white, fontSize: 15, fontWeight: FontWeight.w800, height: 1.3),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (item['desc'] != null && item['desc'].toString().isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      item['desc'],
                      style: const TextStyle(color: Neo.textMuted, fontSize: 11, height: 1.4),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DrawerHeader extends StatefulWidget {
  final String username;
  final String role;
  final String expiredDate;

  const _DrawerHeader({required this.username, required this.role, required this.expiredDate});

  @override
  State<_DrawerHeader> createState() => _DrawerHeaderState();
}

class _DrawerHeaderState extends State<_DrawerHeader> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _fade;
  late Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _slide = Tween<Offset>(begin: const Offset(0, 0.2), end: Offset.zero)
        .animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
    _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rColor = _roleColor(widget.role);
    return Container(
      height: 200,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(color: Neo.bg, border: Border(bottom: BorderSide(color: Neo.black, width: 3))),
      child: Stack(
        children: [
          Positioned.fill(child: Container(color: Neo.cream)),
          Positioned(
            right: -30,
            bottom: -30,
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rColor.withOpacity(0.12),
                border: Border.all(color: Neo.black, width: 2),
              ),
            ),
          ),
          Positioned(
            left: -20,
            top: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: rColor.withOpacity(0.08),
                border: Border.all(color: Neo.black, width: 2),
              ),
            ),
          ),
          Positioned.fill(
            child: SafeArea(
              child: FadeTransition(
                opacity: _fade,
                child: SlideTransition(
                  position: _slide,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 70,
                            height: 70,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: rColor,
                              border: Border.all(color: Neo.black, width: 3),
                            ),
                            child: ClipOval(
                              child: Image.asset(
                                'assets/images/PP.jpg',
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => Container(
                                  color: Neo.cream,
                                  child: Icon(_roleIcon(widget.role), size: 32, color: Neo.black),
                                ),
                              ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: const EdgeInsets.all(3),
                              decoration: BoxDecoration(
                                color: rColor,
                                shape: BoxShape.circle,
                                border: Border.all(color: Neo.white, width: 2),
                              ),
                              child: Icon(_roleIcon(widget.role), size: 9, color: Neo.white),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(widget.username, style: const TextStyle(color: Neo.black, fontSize: 16, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 3),
                      NeoChip(label: widget.role.toUpperCase(), color: rColor),
                      const SizedBox(height: 4),
                      Text('Exp: ${widget.expiredDate}', style: const TextStyle(color: Neo.textMuted, fontSize: 10)),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool isDestructive;

  const _DrawerItem({required this.icon, required this.label, required this.onTap, this.isDestructive = false});

  @override
  State<_DrawerItem> createState() => _DrawerItemState();
}

class _DrawerItemState extends State<_DrawerItem> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.isDestructive ? Neo.red : Neo.black;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapUp: (_) {
        setState(() => _pressed = false);
        widget.onTap();
      },
      onTapCancel: () => setState(() => _pressed = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 100),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        decoration: BoxDecoration(
          color: _pressed ? (widget.isDestructive ? Neo.red : Neo.yellow) : Neo.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Neo.black, width: 2.5),
          boxShadow: _pressed ? [] : Neo.shadow(offset: 3),
        ),
        child: Row(
          children: [
            Icon(widget.icon, color: color, size: 18),
            const SizedBox(width: 14),
            Text(widget.label, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios_rounded, color: Neo.textMuted, size: 12),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _NavButton({required this.icon, required this.label, required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: active ? ThemeController.buttonColor.value : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: active ? Border.all(color: Neo.black, width: 2) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 22, color: active ? Neo.black : Neo.textMuted),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                color: active ? Neo.black : Neo.textMuted,
                fontSize: 10,
                fontWeight: active ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final String label;
  const _NavItem({required this.icon, required this.label});
}

PageRoute _slideRoute(Widget page) => PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero)
            .animate(CurvedAnimation(parent: anim, curve: Curves.easeOutCubic)),
        child: FadeTransition(opacity: anim, child: child),
      ),
    );

class _GengarClockPainter extends CustomPainter {
  final DateTime dateTime;
  _GengarClockPainter({required this.dateTime});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    canvas.drawCircle(center, radius, Paint()..color = _gengarBg..style = PaintingStyle.fill);
    canvas.drawCircle(
      center,
      radius - 2,
      Paint()
        ..color = _neonPurple.withOpacity(0.3)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final tickPaint = Paint()
      ..color = _gengarMuted.withOpacity(0.5)
      ..strokeWidth = 1.5;
    for (int i = 0; i < 60; i++) {
      if (i % 5 == 0) continue;
      final angle = i * (pi / 30) - pi / 2;
      final p1 = Offset(center.dx + (radius - 6) * cos(angle), center.dy + (radius - 6) * sin(angle));
      final p2 = Offset(center.dx + (radius - 3) * cos(angle), center.dy + (radius - 3) * sin(angle));
      canvas.drawLine(p1, p2, tickPaint);
    }

    for (int i = 0; i < 12; i++) {
      final angle = i * (pi / 6) - pi / 2;
      final p1 = Offset(center.dx + (radius - 12) * cos(angle), center.dy + (radius - 12) * sin(angle));
      final p2 = Offset(center.dx + (radius - 4) * cos(angle), center.dy + (radius - 4) * sin(angle));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = _neonPurple
          ..strokeWidth = 2,
      );

      final textPainter = TextPainter(
        text: TextSpan(
          text: '${i == 0 ? 12 : i}',
          style: const TextStyle(color: _gengarText, fontSize: 8, fontWeight: FontWeight.bold),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final numberOffset = Offset(
        center.dx + (radius - 20) * cos(angle) - textPainter.width / 2,
        center.dy + (radius - 20) * sin(angle) - textPainter.height / 2,
      );
      textPainter.paint(canvas, numberOffset);
    }

    void drawHand(double angle, double length, double width, Color color) {
      final p1 = center;
      final p2 = Offset(center.dx + length * cos(angle), center.dy + length * sin(angle));
      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = color
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );
    }

    final hourAngle = (dateTime.hour % 12) * (pi / 6) + (dateTime.minute * (pi / 360)) - pi / 2;
    drawHand(hourAngle, radius * 0.5, 4, _gengarText);

    final minuteAngle = dateTime.minute * (pi / 30) + (dateTime.second * (pi / 1800)) - pi / 2;
    drawHand(minuteAngle, radius * 0.7, 3, _neonPurple);

    final secondAngle = dateTime.second * (pi / 30) - pi / 2;
    drawHand(secondAngle, radius * 0.8, 1.5, Colors.pinkAccent);

    canvas.drawCircle(center, 4, Paint()..color = _neonPurple);
    canvas.drawCircle(center, 2, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant _GengarClockPainter oldDelegate) => oldDelegate.dateTime != dateTime;
}

class NewsMedia extends StatefulWidget {
  final String url;
  const NewsMedia({super.key, required this.url});

  @override
  State<NewsMedia> createState() => _NewsMediaState();
}

class _NewsMediaState extends State<NewsMedia> {
  VideoPlayerController? _ctrl;

  @override
  void initState() {
    super.initState();
    if (_isVideo(widget.url)) {
      _ctrl = VideoPlayerController.networkUrl(Uri.parse(widget.url))
        ..initialize().then((_) {
          if (mounted) setState(() {});
          _ctrl?.setLooping(true);
          _ctrl?.setVolume(0);
          _ctrl?.play();
        });
    }
  }

  bool _isVideo(String url) =>
      url.endsWith('.mp4') || url.endsWith('.webm') || url.endsWith('.mov') || url.endsWith('.mkv');

  @override
  void dispose() {
    _ctrl?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isVideo(widget.url)) {
      if (_ctrl?.value.isInitialized == true) {
        return AspectRatio(aspectRatio: _ctrl!.value.aspectRatio, child: VideoPlayer(_ctrl!));
      }
      return Container(
        color: Neo.cream,
        child: const Center(
          child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Neo.black)),
        ),
      );
    }
    return Image.network(
      widget.url,
      fit: BoxFit.cover,
      loadingBuilder: (_, child, progress) => progress == null
          ? child
          : Container(
              color: Neo.cream,
              child: Center(
                child: CircularProgressIndicator(
                  value: progress.expectedTotalBytes != null
                      ? progress.cumulativeBytesLoaded / progress.expectedTotalBytes!
                      : null,
                  strokeWidth: 2,
                  color: Neo.black,
                ),
              ),
            ),
      errorBuilder: (_, __, ___) => Container(color: Neo.cream, child: const Icon(Icons.broken_image_outlined, color: Neo.textMuted, size: 32)),
    );
  }
}

class Theme3DPage extends StatefulWidget {
  const Theme3DPage({super.key});
  @override
  State<Theme3DPage> createState() => _Theme3DPageState();
}

class _Theme3DPageState extends State<Theme3DPage> with SingleTickerProviderStateMixin {
  late final AnimationController _motion = AnimationController(vsync: this, duration: const Duration(seconds: 7))..repeat();
  late Color _draftText = ThemeController.textColor.value;
  late Color _draftButton = ThemeController.buttonColor.value;
  late Color _draftBackground = ThemeController.backgroundColor.value;
  bool _applying = false;

  @override
  void initState() {
    super.initState();
    ThemeController.loadSaved().then((_) {
      if (!mounted) return;
      setState(() {
        _draftText = ThemeController.textColor.value;
        _draftButton = ThemeController.buttonColor.value;
        _draftBackground = ThemeController.backgroundColor.value;
      });
    });
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: Listenable.merge([
          ThemeController.textColor,
          ThemeController.buttonColor,
          ThemeController.backgroundColor,
          ThemeController.use3D,
          ThemeController.rainbow,
          _motion,
        ]),
        builder: (context, _) {
          final accent = _draftButton;
          final text = ThemeController.rainbow.value
              ? ThemeController.palette[(DateTime.now().second * 7) % 100]
              : _draftText;
          final bg = _draftBackground;
          final angle = _motion.value * pi * 2;
          return Container(
            color: bg,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 28),
              children: [
                Text('PUSAT TEMA', style: TextStyle(color: text, fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 2)),
                const SizedBox(height: 5),
                Text('Warna teks, tombol, background • masing-masing 100 pilihan', style: TextStyle(color: text.withOpacity(.72))),
                const SizedBox(height: 16),
                Container(
                  height: 150,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [accent.withOpacity(.25), bg], begin: Alignment.topLeft, end: Alignment.bottomRight),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: accent, width: 1.5),
                  ),
                  child: Center(
                    child: Transform(
                      alignment: Alignment.center,
                      transform: Matrix4.identity()
                        ..setEntry(3, 2, 0.0025)
                        ..rotateX(ThemeController.use3D.value ? sin(angle) * .32 : 0)
                        ..rotateY(ThemeController.use3D.value ? angle : 0),
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: accent,
                          borderRadius: BorderRadius.circular(22),
                          boxShadow: [BoxShadow(color: accent.withOpacity(.55), blurRadius: 28, spreadRadius: 3)],
                        ),
                        child: Icon(
                          ThemeController.use3D.value ? Icons.view_in_ar_rounded : Icons.crop_square_rounded,
                          size: 52,
                          color: text,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                _section('MODE TAMPILAN', text, bg, [
                  Row(
                    children: [
                      Expanded(child: _modeButton('Tema 2D', Icons.crop_square_rounded, false, accent, text)),
                      const SizedBox(width: 10),
                      Expanded(child: _modeButton('Tema 3D', Icons.view_in_ar_rounded, true, accent, text)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => ThemeController.rainbow.value = !ThemeController.rainbow.value,
                    icon: const Icon(Icons.auto_awesome),
                    label: Text(ThemeController.rainbow.value ? 'Warna-warni: AKTIF' : 'Aktifkan tema warna-warni'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: text,
                      side: BorderSide(color: accent),
                      minimumSize: const Size.fromHeight(44),
                    ),
                  ),
                ]),
                const SizedBox(height: 12),
                _paletteSection('WARNA TEKS (100 PILIHAN)', text, _draftText, (c) => _draftText = c),
                const SizedBox(height: 12),
                _paletteSection('WARNA TOMBOL (100 PILIHAN)', text, _draftButton, (c) => _draftButton = c),
                const SizedBox(height: 12),
                _paletteSection('WARNA BACKGROUND (100 PILIHAN)', text, _draftBackground, (c) => _draftBackground = c),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _applying
                        ? null
                        : () async {
                            setState(() => _applying = true);
                            try {
                              await ThemeController.applyAndSave(
                                text: _draftText,
                                button: _draftButton,
                                background: _draftBackground,
                              );
                              if (mounted) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(const SnackBar(content: Text('Tema berhasil diterapkan ke aplikasi dan disimpan.')));
                              }
                            } catch (e) {
                              if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal menyimpan tema: $e')));
                            } finally {
                              if (mounted) setState(() => _applying = false);
                            }
                          },
                    icon: const Icon(Icons.check_circle_outline),
                    label: Text(_applying ? 'MENERAPKAN...' : 'TERAPKAN TEMA KE SEMUA HALAMAN'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _draftButton,
                      foregroundColor: _draftText,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: bg.withOpacity(.85),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: accent),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('PRATINJAU LANGSUNG', style: TextStyle(color: text, fontWeight: FontWeight.w900)),
                      const SizedBox(height: 8),
                      Text('Contoh teks mengikuti warna teks pilihan.', style: TextStyle(color: text)),
                      const SizedBox(height: 10),
                      FilledButton(
                        onPressed: () {},
                        style: FilledButton.styleFrom(backgroundColor: accent, foregroundColor: text),
                        child: const Text('Contoh tombol'),
                      ),
                      Text(
                        'Tema 2D/3D dan pilihan warna diterapkan ke tema aplikasi.',
                        style: TextStyle(color: text.withOpacity(.7), fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      );

  Widget _section(String title, Color text, Color bg, List<Widget> children) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: bg.withOpacity(.9),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ThemeController.activeButton.withOpacity(.7)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: text, fontWeight: FontWeight.w900, letterSpacing: 1.1)),
            const SizedBox(height: 10),
            ...children,
          ],
        ),
      );

  Widget _paletteSection(String title, Color text, Color selectedColor, ValueChanged<Color> onSelect) => Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ThemeController.backgroundColor.value.withOpacity(.92),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: ThemeController.activeButton.withOpacity(.55)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: TextStyle(color: text, fontWeight: FontWeight.w900, letterSpacing: .5)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: List.generate(ThemeController.palette.length, (i) {
                final color = ThemeController.palette[i];
                final selected = color.value == selectedColor.value;
                return GestureDetector(
                  onTap: () => setState(() => onSelect(color)),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(9),
                      border: Border.all(color: selected ? Colors.white : Colors.white24, width: selected ? 3 : 1),
                      boxShadow: selected ? [BoxShadow(color: color.withOpacity(.6), blurRadius: 9)] : null,
                    ),
                    child: selected ? const Icon(Icons.check, color: Colors.white, size: 18) : null,
                  ),
                );
              }),
            ),
          ],
        ),
      );

  Widget _modeButton(String label, IconData icon, bool threeD, Color accent, Color text) {
    final active = ThemeController.use3D.value == threeD;
    return OutlinedButton.icon(
      onPressed: () => setState(() => ThemeController.use3D.value = threeD),
      style: OutlinedButton.styleFrom(
        backgroundColor: active ? accent.withOpacity(.22) : Colors.transparent,
        foregroundColor: text,
        side: BorderSide(color: active ? accent : text.withOpacity(.35)),
        padding: const EdgeInsets.symmetric(vertical: 13),
      ),
      icon: Icon(icon),
      label: Text(label, maxLines: 1, style: const TextStyle(fontSize: 12)),
    );
  }
}
