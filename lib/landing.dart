import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'theme/neo.dart';
import 'login_page.dart';

class LandingPage extends StatefulWidget {
  const LandingPage({super.key});

  @override
  State<LandingPage> createState() => _LandingPageState();
}

class _LandingPageState extends State<LandingPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ac;
  late final Animation<double> _fade;
  late final Animation<Offset> _slide;

  @override
  void initState() {
    super.initState();
    _ac = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fade = CurvedAnimation(parent: _ac, curve: Curves.easeOut);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic));
    _ac.forward();
  }

  @override
  void dispose() {
    _ac.dispose();
    super.dispose();
  }

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gagal membuka $url")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Neo.cream,
      body: NeoBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            child: FadeTransition(
              opacity: _fade,
              child: SlideTransition(
                position: _slide,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ── HEADER DARKFLAME (TANPA KOTAK) ──
                    Center(
                      child: Text(
                        "DARKFLAME",
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w900,
                          color: Neo.black,
                          letterSpacing: 4,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // ── KOTAK HERO ──
                    NeoCard(
                      color: Neo.white,
                      padding: const EdgeInsets.all(20),
                      radius: Neo.radiusL,
                      borderW: Neo.borderWB,
                      shadowOffset: 8,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              NeoChip(label: "v2.0", color: Neo.lime, icon: Icons.bolt_rounded),
                              const SizedBox(width: 8),
                              NeoChip(label: "Saweria UI", color: Neo.pink, icon: Icons.palette_rounded),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Text("Selamat Datang,\nSobat DarkFlame!", style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.1, color: Neo.black)),
                          const SizedBox(height: 12),
                          Text("Aplikasi dengan desain brutalist yang elegan dan fitur terlengkap. Dibangun langsung oleh tim DarkFlame.", style: TextStyle(fontSize: 13, color: Neo.textMuted, fontWeight: FontWeight.w500)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // ── STATS ROW ──
                    Row(
                      children: [
                        Expanded(child: _StatTile(color: Neo.cyan, icon: Icons.shield_rounded, label: "Aman", value: "100%")),
                        const SizedBox(width: 12),
                        Expanded(child: _StatTile(color: Neo.lime, icon: Icons.bolt_rounded, label: "Cepat", value: "FAST")),
                        const SizedBox(width: 12),
                        Expanded(child: _StatTile(color: Neo.pink, icon: Icons.favorite_rounded, label: "Support", value: "24/7")),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ── HALAMAN GESER: DEVELOPER ──
                    NeoCard(
                      color: Neo.blue,
                      padding: const EdgeInsets.all(22),
                      radius: Neo.radiusL,
                      borderW: Neo.borderWB,
                      shadowOffset: 7,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.keyboard_double_arrow_up_rounded, color: Neo.white, size: 26), 
                              const SizedBox(width: 8), 
                              Text('GESER KE ATAS', style: TextStyle(color: Neo.white, fontSize: 13, fontWeight: FontWeight.w900, letterSpacing: 1.4))
                            ]
                          ),
                          const SizedBox(height: 22),
                          Text('PROJECT BY', style: TextStyle(color: Neo.white.withOpacity(0.7), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 2)),
                          const SizedBox(height: 6),
                          Text('dhanz', style: TextStyle(color: Neo.white, fontSize: 32, fontWeight: FontWeight.w900, letterSpacing: 1.5)),
                          const SizedBox(height: 12),
                          Divider(color: Neo.white.withOpacity(0.5)),
                          const SizedBox(height: 10),
                          Text('DEV @dhanzofficial', style: TextStyle(color: Neo.white, fontSize: 16, fontWeight: FontWeight.w800)),
                          const SizedBox(height: 8),
                          Text('Terima kasih sudah menggunakan project ini. Geser lagi untuk melihat ringkasan fitur.', style: TextStyle(color: Neo.white, fontSize: 12, height: 1.5)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── HALAMAN GESER: FITUR ──
                    NeoCard(
                      color: Neo.white,
                      padding: const EdgeInsets.all(20),
                      radius: Neo.radiusL,
                      borderW: Neo.borderWB,
                      shadowOffset: 6,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.widgets_rounded, color: Neo.purple, size: 24), 
                              const SizedBox(width: 8), 
                              Expanded(child: Text('FITUR PROJECT', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, letterSpacing: 1, color: Neo.black)))
                            ]
                          ),
                          const SizedBox(height: 8),
                          Text('Ringkasan modul yang tersedia. Akses fitur sesuai izin dan aturan layanan terkait.', style: TextStyle(color: Neo.textMuted, fontSize: 12, height: 1.4)),
                          const SizedBox(height: 16),
                          _FeatureRow(icon: Icons.confirmation_number_rounded, title: 'Utilitas nomor', detail: 'Peralatan pengelolaan dan pemeriksaan nomor yang sah.', color: Neo.cyan),
                          _FeatureRow(icon: Icons.groups_rounded, title: 'Group tools', detail: 'Utilitas pengelolaan grup dengan izin admin.', color: Neo.lime),
                          _FeatureRow(icon: Icons.devices_rounded, title: 'Panel perangkat', detail: 'Kontrol perangkat milik sendiri atau yang sudah memberi izin.', color: Neo.pink),
                          _FeatureRow(icon: Icons.cloud_sync_rounded, title: 'Update & maintenance', detail: 'Status aplikasi dan tautan update dari API.', color: Neo.yellow),
                          const SizedBox(height: 8),
                          Text('GESER LAGI UNTUK MENUJU LOGIN', textAlign: TextAlign.center, style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 1.1, color: Neo.black)),
                          const SizedBox(height: 10),
                          Center(child: Icon(Icons.keyboard_double_arrow_down_rounded, size: 30, color: Neo.blue)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),

                    // ── CTA LOGIN ──
                    NeoButton(
                      label: "Login ke DarkFlame",
                      icon: Icons.rocket_launch_rounded,
                      color: Neo.yellow,
                      height: 60,
                      shadowOffset: 6,
                      onPressed: () => Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginPage())),
                    ),
                    const SizedBox(height: 24),

                    // ── TOMBOL SUPPORT & SOSMED (Bawah) ──
                    NeoButton(
                      label: "Hubungi Support",
                      icon: Icons.support_agent_rounded,
                      color: Neo.white,
                      height: 56,
                      shadowOffset: 5,
                      onPressed: () => _openUrl("https://t.me/DarkFlameproject"),
                    ),
                    const SizedBox(height: 24),

                    NeoCard(
                      color: Neo.cream,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const NeoSectionHeader(title: "Channel Official", icon: Icons.public_rounded, color: Neo.purple),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(child: _SocialTile(icon: Icons.telegram_rounded, label: "Telegram", color: Neo.cyan, onTap: () => _openUrl("https://t.me/DarkFlameproject"))),
                              const SizedBox(width: 10),
                              Expanded(child: _SocialTile(icon: Icons.music_note_rounded, label: "TikTok", color: Neo.pink, onTap: () => _openUrl("https://tiktok.com/@zsnthan"))),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    Center(
                      child: Text(
                        "© 2026 DARKFLAME • ALL RIGHTS RESERVED",
                        style: TextStyle(color: Neo.textMuted, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.8),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;
  final Color color;
  const _FeatureRow({required this.icon, required this.title, required this.detail, required this.color});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 42, height: 42, decoration: BoxDecoration(color: color, border: Border.all(color: Neo.black, width: 2), borderRadius: BorderRadius.circular(10)), child: Icon(icon, color: Neo.black, size: 22)),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: Neo.black)), const SizedBox(height: 3), Text(detail, style: TextStyle(fontSize: 11, color: Neo.textMuted, height: 1.35))])),
    ]),
  );
}

class _StatTile extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String label;
  final String value;

  const _StatTile({required this.color, required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      shadowOffset: 5,
      child: Column(
        children: [
          Icon(icon, size: 22, color: Neo.black),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(color: Neo.black, fontSize: 14, fontWeight: FontWeight.w900)),
          Text(label.toUpperCase(), style: TextStyle(color: Neo.black, fontSize: 9.5, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

class _SocialTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _SocialTile({required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return NeoCard(
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 16),
      shadowOffset: 5,
      onTap: onTap,
      child: Column(
        children: [
          Icon(icon, color: Neo.black, size: 24),
          const SizedBox(height: 6),
          Text(label, style: TextStyle(color: Neo.black, fontSize: 12, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}