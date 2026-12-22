import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class TentangScreen extends StatelessWidget {
  const TentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B5E20),
        title: Text(
          'Tentang Aplikasi',
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 100),
        child: Column(
          children: [
            // ── Logo ──────────────────────────────────────────────────────
            Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF1B5E20).withValues(alpha: 0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(Icons.home_work_rounded, size: 55, color: Colors.white),
            ),
            const SizedBox(height: 16),
            Text(
              'Kost.in UNP',
              style: GoogleFonts.poppins(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF1B5E20),
              ),
            ),
            Text(
              'Versi 1.0.0',
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 24),

            // ── Deskripsi ─────────────────────────────────────────────────
            _InfoCard(
              icon: Icons.info_outline_rounded,
              title: 'Tentang Kost.in UNP',
              content:
                  'Kost.in UNP adalah aplikasi pencarian kost untuk mahasiswa Universitas Negeri Padang (UNP). '
                  'Kami membantu mahasiswa menemukan hunian terbaik di sekitar kampus dengan mudah, cepat, dan terpercaya.',
            ),
            const SizedBox(height: 14),

            // ── Fitur ─────────────────────────────────────────────────────
            _FiturCard(),
            const SizedBox(height: 14),

            // ── UNP info ─────────────────────────────────────────────────
            _InfoCard(
              icon: Icons.school_rounded,
              title: 'Universitas Negeri Padang',
              content:
                  'Jl. Prof. Dr. Hamka, Air Tawar Barat, Padang Utara, Kota Padang, Sumatera Barat 25131\n\n'
                  'Website: unp.ac.id',
            ),
            const SizedBox(height: 14),

            // ── Kontak ────────────────────────────────────────────────────
            _InfoCard(
              icon: Icons.contact_support_rounded,
              title: 'Hubungi Kami',
              content:
                  const String.fromEnvironment('PUBLIC_CONTACT', defaultValue: 'Kontak belum tersedia.'),
            ),
            const SizedBox(height: 24),

            // ── Footer ────────────────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  const Icon(Icons.favorite_rounded, color: Color(0xFFFFD700), size: 28),
                  const SizedBox(height: 8),
                  Text(
                    'Dibuat dengan ❤️ untuk mahasiswa UNP',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 13,
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '© 2026 Kost.in UNP. All rights reserved.',
                    style: GoogleFonts.poppins(fontSize: 11, color: Colors.white70),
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

// ── Info Card ─────────────────────────────────────────────────────────────────

class _InfoCard extends StatelessWidget {
  const _InfoCard({
    required this.icon,
    required this.title,
    required this.content,
  });
  final IconData icon;
  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: const Color(0xFF1B5E20), size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          Text(
            content,
            style: GoogleFonts.poppins(fontSize: 13, color: Colors.black87, height: 1.5),
          ),
        ],
      ),
    );
  }
}

// ── Fitur Card ────────────────────────────────────────────────────────────────

class _FiturCard extends StatelessWidget {
  final _fiturs = const [
    (Icons.search_rounded, 'Pencarian Cepat', 'Cari kost berdasarkan nama atau alamat'),
    (Icons.filter_list_rounded, 'Filter Canggih', 'Filter harga, tipe, jarak & fasilitas'),
    (Icons.favorite_rounded, 'Favorit', 'Simpan kost favorit untuk akses cepat'),
    (Icons.location_on_rounded, 'Lokasi Akurat', 'Data kost sekitar kampus UNP Padang'),
  ];

  const _FiturCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.star_rounded, color: Color(0xFF1B5E20), size: 20),
              const SizedBox(width: 8),
              Text(
                'Fitur Utama',
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1B5E20),
                ),
              ),
            ],
          ),
          const Divider(height: 16),
          ..._fiturs.map(
            (f) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B5E20).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(f.$1, color: const Color(0xFF1B5E20), size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          f.$2,
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          f.$3,
                          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
