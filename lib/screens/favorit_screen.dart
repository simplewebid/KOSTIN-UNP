import 'package:flutter/material.dart';
import '../ui/design.dart';
import '../ui/property.dart';
import 'package:provider/provider.dart';

import '../models/kost_model.dart';
import '../providers/kost_provider.dart';
import 'detail_kost_screen.dart';

class FavoritScreen extends StatefulWidget {
  const FavoritScreen({super.key});

  @override
  State<FavoritScreen> createState() => _FavoritScreenState();
}

class _FavoritScreenState extends State<FavoritScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KostProvider>().loadFavorits();
    });
  }

  @override
  Widget build(BuildContext context) {
    final favorits = context.watch<KostProvider>().favorits;

    return Scaffold(
        appBar: AppBar(title: const Text('Favorit saya')),
        body: ReadingWidth(
            child: ListView.builder(
                padding: Design.inset,
                itemCount: 1 + favorits.length,
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: Text(
                            favorits.isEmpty
                                ? 'Belum ada favorit. Simpan kost dari daftar untuk melihatnya di sini.'
                                : '${favorits.length} kost tersimpan',
                            style: Design.meta));
                  }
                  final k = favorits[i - 1];
                  return PropertyRow(
                      kost: k,
                      open: () => Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => DetailKostScreen(kost: k))),
                      favorite: () => _confirmRemove(context, k));
                })));
  }

  Future<void> _confirmRemove(BuildContext context, KostModel kost) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Favorit?',
            style: TextStyle(fontWeight: FontWeight.w600)),
        content: Text(
          'Hapus "${kost.nama}" dari daftar favorit?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: TextStyle()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context.read<KostProvider>().toggleFavorit(kost);
    }
  }
}
