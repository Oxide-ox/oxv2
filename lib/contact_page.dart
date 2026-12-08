import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'theme/neo.dart';

class _Contact {
  final String label;
  final String handle;
  final IconData icon;
  final Color color;
  final String url;

  const _Contact({
    required this.label,
    required this.handle,
    required this.icon,
    required this.color,
    required this.url,
  });
}

const _contacts = [
  _Contact(
    label: 'Telegram',
    handle: 'Telegram Developer',
    icon: FontAwesomeIcons.telegram,
    color: Color(0xFF39A7E0),
    url: 'https://t.me/Virzofc',
  ),
  _Contact(
    label: 'Telegram',
    handle: 'Telegram Founder',
    icon: FontAwesomeIcons.telegram,
    color: Color(0xFF25D366),
    url: 'https://t.me/SARXXGANTENG',
  ),
  _Contact(
    label: 'Telegram',
    handle: 'Chanel Information Oxide',
    icon: FontAwesomeIcons.telegram,
    color: Color(0xFFEE1D52),
    url: 'https://t.me/informationoxide',
  ),
];

class ContactPage extends StatefulWidget {
  const ContactPage({super.key});

  @override
  State<ContactPage> createState() => _ContactPageState();
}

class _ContactPageState extends State<ContactPage> {
  Future<void> _launch(String url) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Tidak dapat membuka link'),
          backgroundColor: Neo.black,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: const BorderSide(color: Neo.yellow, width: 2),
          ),
        ));
      }
    }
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
          'CUSTOMER SERVICE',
          style: TextStyle(
            color: Neo.black,
            fontSize: 16,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(3),
          child: Container(color: Neo.black, height: 3),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const SizedBox(height: 20),

            Container(
              width: 90, height: 90,
              decoration: BoxDecoration(
                color: Neo.yellow,
                borderRadius: BorderRadius.circular(Neo.radiusM),
                border: Border.all(color: Neo.black, width: 4),
                boxShadow: Neo.shadow(offset: 8),
              ),
              child: const Icon(Icons.support_agent_rounded, color: Neo.black, size: 44),
            ),

            const SizedBox(height: 20),

            const Text(
              'Ada yang bisa kami bantu?',
              style: TextStyle(
                color: Neo.black,
                fontSize: 22,
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Halo pengguna apk Oxide-ox ada kendala\nsilahkan hubungi akun kami di bawah ini.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Neo.textMuted,
                fontSize: 13,
                height: 1.6,
              ),
            ),

            const SizedBox(height: 16),

            NeoChip(label: 'BIASANYA MERESPONS DALAM BEBERAPA MENIT', icon: Icons.circle, color: Neo.cyan),

            const SizedBox(height: 28),

            ..._contacts.asMap().entries.map((entry) {
              final c = entry.value;
              return Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: NeoCard(
                  onTap: () => _launch(c.url),
                  child: Row(
                    children: [
                      Container(
                        width: 50, height: 50,
                        decoration: BoxDecoration(
                          color: c.color,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Neo.black, width: 3),
                          boxShadow: Neo.shadow(),
                        ),
                        child: Center(
                          child: FaIcon(c.icon, color: Neo.white, size: 22),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              c.label,
                              style: const TextStyle(
                                color: Neo.black,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              c.handle,
                              style: const TextStyle(
                                color: Neo.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 32, height: 32,
                        decoration: BoxDecoration(
                          color: Neo.cream,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Neo.black, width: 2),
                        ),
                        child: const Icon(Icons.arrow_forward_ios_rounded, color: Neo.black, size: 14),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}
