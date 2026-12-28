import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../ui/design.dart';

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});
  Future<void> _open(BuildContext context, String address) async {
    try {
      if (await launchUrl(Uri.parse(address),
          mode: LaunchMode.externalApplication)) return;
    } on PlatformException catch (e) {
      debugPrint('Tautan pengembang: $e');
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Tautan tidak dapat dibuka.')));
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: const Text('Tentang aplikasi')),
      body: SafeArea(
          top: false,
          child: ReadingWidth(
              child: ListView(padding: Design.inset, children: [
            Row(children: [
              Image.asset('assets/brand/rumah.png',
                  width: 64, height: 64, excludeFromSemantics: true),
              const SizedBox(width: 16),
              const Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text('Kost.in UNP', style: Design.title),
                    Text('Versi 2.0.0', style: Design.meta)
                  ]))
            ]),
            Design.section,
            const Text(
                'Kost.in UNP membantu mahasiswa menemukan informasi kos di sekitar Universitas Negeri Padang berdasarkan lokasi, harga, fasilitas, dan kebutuhan masing-masing.'),
            const Divider(height: 40),
            const Text('Pengembang', style: Design.meta),
            Design.gap,
            const Text('Afriansyah', style: Design.heading),
            const Text('Pendidikan Teknik Elektro\nUniversitas Negeri Padang'),
            Design.gap,
            for (final link in [
              (Icons.language, 'Website', 'https://afriansyah.me'),
              (Icons.code, 'GitHub', 'https://github.com/simplewebid')
            ])
              ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Icon(link.$1, color: Design.green),
                  title: Text(link.$2),
                  subtitle: Text(link.$3),
                  trailing: const Icon(Icons.open_in_new, size: 18),
                  onTap: () => _open(context, link.$3)),
            const Divider(height: 40),
            const Text(
                'Proyek independen mahasiswa, bukan aplikasi resmi Universitas Negeri Padang.',
                style: Design.meta),
            Design.section,
            const Text('© 2026 Afriansyah', style: Design.meta)
          ]))));
}
