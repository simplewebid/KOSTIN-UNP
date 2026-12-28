import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/kost_model.dart';
import '../providers/kost_provider.dart';
import '../services/external_links.dart';
import '../ui/design.dart';
import '../ui/property.dart';

class DetailKostScreen extends StatelessWidget {
  const DetailKostScreen({super.key, required this.kost});
  final KostModel kost;

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KostProvider>();
    final saved = provider.isFavorit(kost.id!);
    final groups = kost.presentation?.facilityGroups ??
        [FacilityGroup(label: 'Fasilitas', items: kost.fasilitas)];
    final hasContacts = kost.presentation?.contacts.isNotEmpty ?? false;
    final hasMapsLink = kost.presentation?.mapsUrl.isNotEmpty ?? false;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail kost'),
        actions: [
          FavoriteAction(
            saved,
            () => provider.toggleFavorit(kost.copyWith(isFavorit: saved)),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ReadingWidth(
          child: ListView(
            padding: Design.inset,
            children: [
              ClipRRect(
                borderRadius: Design.radius,
                child: AspectRatio(
                  aspectRatio: 16 / 9,
                  child: Stack(fit: StackFit.expand, children: [
                    PropertyPhoto(kost),
                    Align(
                        alignment: Alignment.bottomRight,
                        child: Padding(
                            padding: const EdgeInsets.all(8),
                            child: IconButton.filled(
                                tooltip: 'Perbesar foto',
                                onPressed: () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                        builder: (_) => Scaffold(
                                            backgroundColor: Colors.black,
                                            appBar:
                                                AppBar(title: Text(kost.nama)),
                                            body: SafeArea(
                                                child: InteractiveViewer(
                                                    maxScale: 4,
                                                    child: SizedBox.expand(
                                                        child: PropertyPhoto(
                                                            kost,
                                                            fit: BoxFit.contain))))))),
                                icon: const Icon(Icons.fullscreen))))
                  ]),
                ),
              ),
              Design.section,
              Text(kost.nama, style: Design.title),
              Design.gap,
              RentLabel(kost, detailed: true),
              Design.gap,
              Text('${categoryLabel(kost)} · ${kost.jarakFormatted}',
                  style: Design.meta),
              Design.gap,
              Text(kost.alamat),
              Design.gap,
              const Text(
                'Harga dan ketersediaan dapat berubah. Hubungi pemilik kos untuk konfirmasi.',
                style: Design.meta,
              ),
              const Divider(height: 40),
              const Text('Deskripsi', style: Design.heading),
              Design.gap,
              Text(kost.deskripsi),
              const Divider(height: 40),
              const Text('Fasilitas', style: Design.heading),
              for (final group in groups) ...[
                Padding(
                  padding: const EdgeInsets.only(top: 16, bottom: 8),
                  child: Row(children: [
                    Icon(_facilityIcon(group.label),
                        size: 20, color: Design.green),
                    const SizedBox(width: 8),
                    Expanded(child: Text(group.label, style: Design.heading))
                  ]),
                ),
                for (final item in group.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text('•  $item'),
                  ),
              ],
              const Divider(height: 40),
              FilledButton.icon(
                onPressed: hasContacts ? () => _openWhatsApp(context) : null,
                icon: const Icon(Icons.chat_outlined),
                label: const Text('Hubungi via WhatsApp'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: hasMapsLink ? () => _openMaps(context) : null,
                icon: const Icon(Icons.map_outlined),
                label: const Text('Buka Google Maps'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _facilityIcon(String group) {
    final label = group.toLowerCase();
    if (label.contains('mandi')) return Icons.shower_outlined;
    if (label.contains('internet')) return Icons.wifi;
    if (label.contains('kamar')) return Icons.bed_outlined;
    if (label == 'dapur') return Icons.kitchen_outlined;
    if (label == 'perabot') return Icons.chair_outlined;
    if (label == 'bersama') return Icons.people_outline;
    return Icons.list_alt_outlined;
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final contacts = kost.presentation?.contacts ?? [];
    if (contacts.length == 1) {
      await _launchWhatsApp(context, contacts.single);
      return;
    }

    if (contacts.isEmpty) return;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: Design.inset,
          children: [
            const Text('Pilih kontak WhatsApp', style: Design.heading),
            Design.gap,
            for (final contact in contacts)
              ListTile(
                leading: const Icon(Icons.chat_outlined),
                title: Text(contact.label),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await _launchWhatsApp(context, contact);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _launchWhatsApp(
      BuildContext context, PropertyContact contact) async {
    final uri = ExternalLinks.whatsappUri(contact.number);
    if (uri == null) {
      _showLaunchError(context, 'Nomor WhatsApp dari katalog tidak valid.');
      return;
    }
    await _launch(context, uri);
  }

  Future<void> _openMaps(BuildContext context) async {
    final url = kost.presentation?.mapsUrl;
    final uri = url == null ? null : ExternalLinks.googleMapsUri(url);
    if (uri == null) {
      _showLaunchError(context, 'Tautan Google Maps tidak valid.');
      return;
    }
    await _launch(context, uri);
  }

  Future<void> _launch(BuildContext context, Uri uri) async {
    try {
      final opened = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
      if (!opened && context.mounted) {
        _showLaunchError(context, 'Tidak dapat membuka aplikasi eksternal.');
      }
    } on PlatformException catch (error) {
      debugPrint('External link launch failed: $error');
      if (context.mounted) {
        _showLaunchError(context, 'Tidak dapat membuka aplikasi eksternal.');
      }
    }
  }

  void _showLaunchError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }
}
