import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/kost_model.dart';
import '../providers/kost_provider.dart';
import 'detail_kost_screen.dart';

class BerandaScreen extends StatefulWidget {
  const BerandaScreen({super.key});

  @override
  State<BerandaScreen> createState() => _BerandaScreenState();
}

class _BerandaScreenState extends State<BerandaScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KostProvider>().loadAllKosts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<KostProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          // ── App Bar ─────────────────────────────────────────────────────
          SliverAppBar(
            expandedHeight: 180,
            floating: false,
            pinned: true,
            backgroundColor: const Color(0xFF1B5E20),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.only(left: 16, bottom: 14),
              title: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kost.in UNP',
                    style: GoogleFonts.poppins(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                  Text(
                    'Temukan kost idamanmu 🏠',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  ),
                ),
                child: Align(
                  alignment: Alignment.centerRight,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 24, top: 24),
                    child: Icon(
                      Icons.home_work_rounded,
                      size: 80,
                      color: Colors.white.withValues(alpha: 0.15),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // ── Stats ────────────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _StatsRow(
              total: provider.totalKost,
              favorit: provider.totalFavorit,
            ),
          ),

          // ── Tipe chips ───────────────────────────────────────────────────
          SliverToBoxAdapter(
            child: _TipeChips(
              selected: provider.filterTipe,
              onSelected: context.read<KostProvider>().setFilterTipe,
            ),
          ),

          // ── Kost List ────────────────────────────────────────────────────
          if (provider.isLoading)
            const SliverFillRemaining(
              child: Center(child: CircularProgressIndicator()),
            )
          else if (provider.filteredKosts.isEmpty)
            const SliverFillRemaining(
              child: _EmptyState(),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, i) => _KostCard(
                    kost: provider.filteredKosts[i],
                    onTap: () => _openDetail(context, provider.filteredKosts[i]),
                    onFavorit: () =>
                        context.read<KostProvider>().toggleFavorit(provider.filteredKosts[i]),
                  ),
                  childCount: provider.filteredKosts.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _openDetail(BuildContext context, KostModel kost) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => DetailKostScreen(kost: kost)),
    );
  }
}

// ── Widgets ───────────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.total, required this.favorit});
  final int total;
  final int favorit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          _StatCard(
            label: 'Total Kost',
            value: '$total',
            icon: Icons.home_work_rounded,
            color: const Color(0xFF1B5E20),
          ),
          const SizedBox(width: 12),
          _StatCard(
            label: 'Favoritku',
            value: '$favorit',
            icon: Icons.favorite_rounded,
            color: Colors.redAccent,
          ),
          const SizedBox(width: 12),
          _StatCard(
            label: 'Area UNP',
            value: '≤5 km',
            icon: Icons.location_on_rounded,
            color: const Color(0xFFFFD700),
            textColor: Colors.black87,
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.textColor = Colors.white,
  });
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, color: textColor, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: textColor,
              ),
            ),
            Text(
              label,
              style: GoogleFonts.poppins(fontSize: 10, color: textColor.withValues(alpha: 0.85)),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _TipeChips extends StatelessWidget {
  const _TipeChips({required this.selected, required this.onSelected});
  final String selected;
  final ValueChanged<String> onSelected;

  static const _tipes = [
    ('semua', 'Semua', Icons.grid_view_rounded),
    ('putra', 'Putra', Icons.male_rounded),
    ('putri', 'Putri', Icons.female_rounded),
    ('campur', 'Campur', Icons.people_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: _tipes
            .map(
              (t) => Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  avatar: Icon(t.$3, size: 16),
                  label: Text(t.$2, style: GoogleFonts.poppins(fontSize: 12)),
                  selected: selected == t.$1,
                  selectedColor: const Color(0xFF1B5E20),
                  labelStyle: GoogleFonts.poppins(
                    color: selected == t.$1 ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                  onSelected: (_) => onSelected(t.$1),
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}

class _KostCard extends StatelessWidget {
  const _KostCard({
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
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Foto placeholder
            Stack(
              children: [
                Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [tipeColor.withValues(alpha: 0.8), tipeColor],
                    ),
                  ),
                  child: const Icon(Icons.home_work_rounded, size: 60, color: Colors.white38),
                ),
                // Tipe badge
                Positioned(
                  top: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: tipeColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      kost.tipeLabel,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                // Favorit button
                Positioned(
                  top: 6,
                  right: 6,
                  child: GestureDetector(
                    onTap: onFavorit,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                      child: Icon(
                        kost.isFavorit ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                        size: 18,
                        color: kost.isFavorit ? Colors.redAccent : Colors.grey,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // Info
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    kost.nama,
                    style: GoogleFonts.poppins(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.location_on_rounded, size: 13, color: Colors.grey),
                      const SizedBox(width: 3),
                      Expanded(
                        child: Text(
                          kost.alamat,
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      // Harga
                      Expanded(
                        child: Text(
                          kost.hargaFormatted,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1B5E20),
                          ),
                        ),
                      ),
                      // Jarak
                      _InfoChip(
                        icon: Icons.directions_walk_rounded,
                        label: kost.jarakFormatted,
                        color: Colors.blueGrey,
                      ),
                      const SizedBox(width: 6),
                      // Rating
                      _InfoChip(
                        icon: Icons.star_rounded,
                        label: kost.rating.toStringAsFixed(1),
                        color: Colors.amber,
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  // Fasilitas chips (max 3)
                  Wrap(
                    spacing: 5,
                    runSpacing: 4,
                    children: kost.fasilitas
                        .take(3)
                        .map(
                          (f) => Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1B5E20).withValues(alpha: 0.08),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              f,
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                color: const Color(0xFF1B5E20),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label, required this.color});
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 2),
        Text(label, style: GoogleFonts.poppins(fontSize: 11, color: Colors.black87)),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.search_off_rounded, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          Text(
            'Tidak ada kost yang ditemukan',
            style: GoogleFonts.poppins(color: Colors.grey, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
