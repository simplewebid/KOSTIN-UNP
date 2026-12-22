import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/kost_model.dart';
import '../providers/kost_provider.dart';
import 'detail_kost_screen.dart';

class CariScreen extends StatefulWidget {
  const CariScreen({super.key});

  @override
  State<CariScreen> createState() => _CariScreenState();
}

class _CariScreenState extends State<CariScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KostProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: Text(
          'Cari Kost',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.white,
          ),
        ),
        actions: [
          if (provider.isFilterActive)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: TextButton.icon(
                onPressed: () {
                  _searchCtrl.clear();
                  context.read<KostProvider>().resetFilters();
                },
                icon: const Icon(Icons.filter_alt_off_rounded, color: Color(0xFFFFD700), size: 18),
                label: Text(
                  'Reset',
                  style: GoogleFonts.poppins(color: const Color(0xFFFFD700), fontSize: 12),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // ── Search bar ─────────────────────────────────────────────────
          Container(
            color: const Color(0xFF1B5E20),
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              controller: _searchCtrl,
              onChanged: context.read<KostProvider>().setSearchQuery,
              style: GoogleFonts.poppins(fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Cari nama atau alamat kost…',
                hintStyle: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
                prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF1B5E20)),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchCtrl.clear();
                          context.read<KostProvider>().clearSearch();
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 16),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // ── Filter Panel ───────────────────────────────────────────────
          _FilterPanel(provider: provider),

          // ── Result count ───────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
            child: Row(
              children: [
                Text(
                  '${provider.filteredKosts.length} kost ditemukan',
                  style: GoogleFonts.poppins(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Colors.black54,
                  ),
                ),
              ],
            ),
          ),

          // ── List ───────────────────────────────────────────────────────
          Expanded(
            child: provider.isLoading
                ? const Center(child: CircularProgressIndicator())
                : provider.filteredKosts.isEmpty
                    ? _buildEmpty()
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: provider.filteredKosts.length,
                        itemBuilder: (ctx, i) {
                          final kost = provider.filteredKosts[i];
                          return _SearchKostTile(
                            kost: kost,
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => DetailKostScreen(kost: kost),
                              ),
                            ),
                            onFavorit: () =>
                                context.read<KostProvider>().toggleFavorit(kost),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            'Tidak ada hasil',
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 15),
          ),
          Text(
            'Coba ubah filter atau kata kunci',
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 12),
          ),
        ],
      ),
    );
  }
}

// ── Filter Panel ──────────────────────────────────────────────────────────────

class _FilterPanel extends StatelessWidget {
  const _FilterPanel({required this.provider});
  final KostProvider provider;

  static const _allFasilitas = [
    'WiFi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor',
    'Parkir Mobil', 'Dapur Bersama', 'Laundry', 'CCTV', 'Jemuran',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Harga
          Row(
            children: [
              Text(
                'Harga maks: ',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
              ),
              Text(
                _formatHarga(provider.maxHarga),
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          Slider(
            value: provider.maxHarga,
            min: 200000,
            max: 1000000,
            divisions: 16,
            activeColor: const Color(0xFF1B5E20),
            onChanged: context.read<KostProvider>().setMaxHarga,
          ),

          // Jarak
          Row(
            children: [
              Text(
                'Jarak maks: ',
                style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
              ),
              Text(
                '${provider.maxJarak.toStringAsFixed(1)} km',
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          Slider(
            value: provider.maxJarak,
            min: 0.2,
            max: 5.0,
            divisions: 24,
            activeColor: const Color(0xFF1B5E20),
            onChanged: context.read<KostProvider>().setMaxJarak,
          ),

          // Fasilitas
          Text(
            'Fasilitas:',
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: _allFasilitas
                .map(
                  (f) => FilterChip(
                    label: Text(f, style: GoogleFonts.poppins(fontSize: 10)),
                    selected: provider.filterFasilitas.contains(f),
                    selectedColor: const Color(0xFF1B5E20).withValues(alpha: 0.15),
                    checkmarkColor: const Color(0xFF1B5E20),
                    onSelected: (_) =>
                        context.read<KostProvider>().toggleFilterFasilitas(f),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  String _formatHarga(double value) {
    final s = value.toInt().toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $s';
  }
}

// ── Search Kost Tile ──────────────────────────────────────────────────────────

class _SearchKostTile extends StatelessWidget {
  const _SearchKostTile({
    required this.kost,
    required this.onTap,
    required this.onFavorit,
  });
  final KostModel kost;
  final VoidCallback onTap;
  final VoidCallback onFavorit;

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
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            // Thumb
            Container(
              width: 90,
              height: 90,
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.horizontal(left: Radius.circular(14)),
                color: tipeColor.withValues(alpha: 0.8),
              ),
              child: const Icon(Icons.home_work_rounded, color: Colors.white38, size: 36),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kost.nama,
                      style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      kost.alamat,
                      style: GoogleFonts.poppins(fontSize: 10, color: Colors.grey),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          kost.hargaFormatted,
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1B5E20),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.directions_walk_rounded, size: 12, color: Colors.blueGrey),
                        Text(
                          ' ${kost.jarakFormatted}  ',
                          style: GoogleFonts.poppins(fontSize: 10, color: Colors.blueGrey),
                        ),
                        const Icon(Icons.star_rounded, size: 12, color: Colors.amber),
                        Text(
                          ' ${kost.rating.toStringAsFixed(1)}',
                          style: GoogleFonts.poppins(fontSize: 10),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Favorit btn
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: GestureDetector(
                onTap: onFavorit,
                child: Icon(
                  kost.isFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: kost.isFavorit ? Colors.redAccent : Colors.grey,
                  size: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
