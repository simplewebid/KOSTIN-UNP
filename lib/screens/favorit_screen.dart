import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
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
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: Text(
          'Favorit Saya',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFFFFD700),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${favorits.length}',
                  style: GoogleFonts.poppins(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.black87,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      body: favorits.isEmpty ? _buildEmpty() : _buildList(context, favorits),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.favorite_border_rounded, size: 80, color: Colors.grey),
          const SizedBox(height: 16),
          Text(
            'Belum ada favorit',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tap ❤️ pada kost yang kamu suka\nuntuk menyimpannya di sini',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<KostModel> favorits) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      itemCount: favorits.length,
      itemBuilder: (ctx, i) {
        final kost = favorits[i];
        return _FavoritTile(
          kost: kost,
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => DetailKostScreen(kost: kost)),
          ),
          onRemove: () => _confirmRemove(context, kost),
        );
      },
    );
  }

  Future<void> _confirmRemove(BuildContext context, KostModel kost) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Hapus Favorit?', style: GoogleFonts.poppins(fontWeight: FontWeight.w600)),
        content: Text(
          'Hapus "${kost.nama}" dari daftar favorit?',
          style: GoogleFonts.poppins(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text('Batal', style: GoogleFonts.poppins()),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text('Hapus', style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirm == true && context.mounted) {
      await context.read<KostProvider>().toggleFavorit(kost);
    }
  }
}

// ── Favorit Tile ──────────────────────────────────────────────────────────────

class _FavoritTile extends StatelessWidget {
  const _FavoritTile({
    required this.kost,
    required this.onTap,
    required this.onRemove,
  });
  final KostModel kost;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  static const _tipeColors = {
    'putra': Color(0xFF1565C0),
    'putri': Color(0xFFAD1457),
    'campur': Color(0xFF1B5E20),
  };

  @override
  Widget build(BuildContext context) {
    final tipeColor = _tipeColors[kost.tipe] ?? Colors.grey;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(16)),
                color: tipeColor.withValues(alpha: 0.85),
              ),
              child: const Icon(Icons.home_work_rounded, color: Colors.white38, size: 40),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kost.nama,
                      style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kost.alamat,
                      style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      kost.hargaFormatted,
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1B5E20),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: tipeColor,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            kost.tipeLabel,
                            style: GoogleFonts.poppins(
                              fontSize: 9,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
                        Text(
                          ' ${kost.rating.toStringAsFixed(1)}',
                          style: GoogleFonts.poppins(fontSize: 10),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.directions_walk_rounded, size: 12, color: Colors.blueGrey),
                        Text(
                          ' ${kost.jarakFormatted}',
                          style: GoogleFonts.poppins(fontSize: 10, color: Colors.blueGrey),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Remove btn
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: GestureDetector(
                onTap: onRemove,
                child: const Icon(Icons.favorite_rounded, color: Colors.redAccent, size: 24),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
