import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'manage_server.dart';
import 'wifi_internal.dart';
import 'wifi_external.dart';
import 'ddos_panel.dart';
import 'nik_check.dart';
import 'tiktok_page.dart';
import 'instagram_page.dart';
import 'qr_gen.dart';
import 'domain_page.dart';
import 'spam_ngl.dart';
import 'rat/rat_client.dart';
import 'rat/rat_device_list_page.dart';
import 'theme/neo.dart';

class _ToolCategory {
  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accent;
  final String count;

  const _ToolCategory({
    required this.id, required this.title, required this.subtitle,
    required this.icon, required this.accent, required this.count,
  });
}

const _categories = [
  _ToolCategory(id: 'ddos',       title: 'DDoS Tools',  subtitle: 'Attack & Server',   icon: Icons.bolt_rounded,               accent: Neo.orange,     count: '2'),
  _ToolCategory(id: 'network',    title: 'Network',      subtitle: 'WiFi & Spam',       icon: Icons.wifi_tethering_rounded,     accent: Neo.yellow,    count: '3'),
  _ToolCategory(id: 'osint',      title: 'OSINT',        subtitle: 'Investigation',     icon: Icons.travel_explore_rounded,     accent: Neo.purple,   count: '4'),
  _ToolCategory(id: 'downloader', title: 'Downloader',   subtitle: 'Social Media',      icon: Icons.cloud_download_rounded,     accent: Neo.pink,     count: '2'),
  _ToolCategory(id: 'utilities',  title: 'Utilities',    subtitle: 'Extra Tools',       icon: Icons.construction_rounded,       accent: Neo.cyan,     count: '3'),
  _ToolCategory(id: 'rat',        title: 'RAT Control',  subtitle: 'Remote Access',     icon: Icons.devices_rounded,            accent: Neo.orange,   count: '1'),
  _ToolCategory(id: 'quick',      title: 'Quick Access', subtitle: 'Favorites',         icon: Icons.rocket_launch_rounded,      accent: Neo.lime,    count: '—'),
];

class ToolsPage extends StatefulWidget {
  final String sessionKey;
  final String userRole;
  final List<Map<String, dynamic>> listDoos;

  const ToolsPage({
    super.key,
    required this.sessionKey,
    required this.userRole,
    required this.listDoos,
  });

  @override
  State<ToolsPage> createState() => _ToolsPageState();
}

class _ToolsPageState extends State<ToolsPage> {
  void _push(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  void _comingSoon() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: const Row(children: [
        Icon(Icons.hourglass_top_rounded, color: Neo.white, size: 16),
        SizedBox(width: 8),
        Text('Coming Soon!', style: TextStyle(color: Neo.white, fontWeight: FontWeight.w600)),
      ]),
      backgroundColor: Neo.black,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: Neo.yellow, width: 2),
      ),
    ));
  }

  void _onCategoryTap(String id) {
    switch (id) {
      case 'ddos':       _showSheet(_ddosItems()); break;
      case 'network':    _showSheet(_networkItems()); break;
      case 'osint':      _showSheet(_osintItems()); break;
      case 'downloader': _showSheet(_downloaderItems()); break;
      case 'utilities':  _showSheet(_utilityItems()); break;
      case 'rat':        _showSheet(_ratItems()); break;
      case 'quick':      _comingSoon(); break;
    }
  }

  List<_ToolItem> _ddosItems() => [
    _ToolItem(icon: Icons.bolt_rounded,     label: 'Attack Panel',  accent: Neo.orange,
        onTap: () => _push(AttackPanel(sessionKey: widget.sessionKey, listDoos: widget.listDoos))),
    _ToolItem(icon: Icons.dns_rounded,      label: 'Manage Server', accent: Neo.yellow,
        onTap: () => _push(ManageServerPage(keyToken: widget.sessionKey))),
  ];

  List<_ToolItem> _networkItems() => [
    _ToolItem(icon: Icons.newspaper_outlined,  label: 'Spam NGL',              accent: Neo.purple,
        onTap: () => _push(const NglPage())),
    _ToolItem(icon: Icons.wifi_off_rounded,    label: 'WiFi Killer (Internal)', accent: Neo.yellow,
        onTap: () => _push(WifiKillerPage())),
    if (['developer', 'all_akses', 'owner', 'vip'].contains(widget.userRole))
      _ToolItem(icon: Icons.router_rounded,    label: 'WiFi Killer (External)', accent: Neo.orange,
          onTap: () => _push(WifiInternalPage(sessionKey: widget.sessionKey))),
  ];

  List<_ToolItem> _osintItems() => [
    _ToolItem(icon: Icons.badge_outlined,      label: 'NIK Detail',    accent: Neo.purple,
        onTap: () => _push(const NikCheckerPage())),
    _ToolItem(icon: Icons.travel_explore_rounded, label: 'Domain OSINT', accent: Neo.blue,
        onTap: () => _push(const DomainOsintPage())),
    _ToolItem(icon: Icons.person_search_rounded, label: 'Phone Lookup', accent: Neo.cyan,
        onTap: _comingSoon, comingSoon: true),
    _ToolItem(icon: Icons.alternate_email_rounded, label: 'Email OSINT', accent: Neo.pink,
        onTap: _comingSoon, comingSoon: true),
  ];

  List<_ToolItem> _downloaderItems() => [
    _ToolItem(icon: Icons.video_library_rounded, label: 'TikTok Downloader',    accent: Neo.pink,
        onTap: () => _push(const TiktokDownloaderPage())),
    _ToolItem(icon: Icons.camera_alt_rounded,    label: 'Instagram Downloader', accent: Neo.purple,
        onTap: () => _push(const InstagramDownloaderPage())),
  ];

  List<_ToolItem> _utilityItems() => [
    _ToolItem(icon: Icons.qr_code_2_rounded,      label: 'QR Generator', accent: Neo.cyan,
        onTap: () => _push(const QrGeneratorPage())),
    _ToolItem(icon: Icons.security_rounded,        label: 'IP Scanner',   accent: Neo.yellow,
        onTap: _comingSoon, comingSoon: true),
    _ToolItem(icon: Icons.network_check_rounded,   label: 'Port Scanner', accent: Neo.lime,
        onTap: _comingSoon, comingSoon: true),
  ];

  List<_ToolItem> _ratItems() => [
    _ToolItem(icon: Icons.devices_rounded,     label: 'Device Dashboard', accent: Neo.orange,
        onTap: () {
          final client = RatClient(widget.sessionKey)..connect();
          _push(RatDeviceListPage(client: client));
        }),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.bg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: NeoCard(
                color: Neo.white,
              child: Row(children: [
                Container(
                  width: 42, height: 42,
                  decoration: BoxDecoration(
                    color: Neo.yellow,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Neo.black, width: 3),
                    boxShadow: Neo.shadow(),
                  ),
                  child: const Icon(Icons.tune_rounded, color: Neo.black, size: 20),
                ),
                const SizedBox(width: 14),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tools Dashboard',
                        style: TextStyle(color: Neo.black, fontSize: 17, fontWeight: FontWeight.w900)),
                    Text('Security & OSINT Suite',
                        style: TextStyle(color: Neo.textMuted, fontSize: 11)),
                  ],
                ),
                const Spacer(),
                NeoChip(label: '${_categories.length} TOOLS', color: Neo.yellow),
              ]),
              ),
            ),

            Expanded(
              child: GridView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 1.05,
                ),
                itemCount: _categories.length,
                itemBuilder: (_, i) => NeoCard(
                  onTap: () => _onCategoryTap(_categories[i].id),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(
                            color: _categories[i].accent,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: Neo.black, width: 3),
                            boxShadow: Neo.shadow(),
                          ),
                          child: Icon(_categories[i].icon, color: Neo.black, size: 20),
                        ),
                        const Spacer(),
                        NeoChip(label: _categories[i].count, color: _categories[i].accent),
                      ]),
                      const Spacer(),
                      Text(_categories[i].title,
                          style: const TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800, height: 1.1)),
                      const SizedBox(height: 3),
                      Text(_categories[i].subtitle,
                          style: const TextStyle(color: Neo.textMuted, fontSize: 11)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSheet(List<_ToolItem> items) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => Container(
        constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.72),
        decoration: const BoxDecoration(
          color: Neo.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          border: Border(top: BorderSide(color: Neo.black, width: 3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12, bottom: 8),
              width: 36, height: 4,
              decoration: BoxDecoration(
                color: Neo.black,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Flexible(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                shrinkWrap: true,
                physics: const BouncingScrollPhysics(),
                itemCount: items.length,
                separatorBuilder: (_, __) => const SizedBox(height: 8),
                itemBuilder: (ctx, i) => NeoCard(
                  onTap: () {
                    Navigator.pop(ctx);
                    items[i].onTap();
                  },
                  child: Row(children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: items[i].accent,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Neo.black, width: 2),
                      ),
                      child: Icon(items[i].icon, color: Neo.black, size: 18),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(items[i].label,
                              style: const TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w800)),
                          if (items[i].comingSoon)
                            const Text('Coming Soon',
                                style: TextStyle(color: Neo.textMuted, fontSize: 10)),
                        ],
                      ),
                    ),
                    items[i].comingSoon
                        ? NeoChip(label: 'SOON', color: Neo.yellow)
                        : Container(
                            width: 28, height: 28,
                            decoration: BoxDecoration(
                              color: Neo.cream,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Neo.black, width: 2),
                            ),
                            child: const Icon(Icons.arrow_forward_ios_rounded, color: Neo.black, size: 12),
                          ),
                  ]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolItem {
  final IconData icon;
  final String label;
  final Color accent;
  final VoidCallback onTap;
  final bool comingSoon;

  const _ToolItem({
    required this.icon, required this.label, required this.accent,
    required this.onTap, this.comingSoon = false,
  });
}
