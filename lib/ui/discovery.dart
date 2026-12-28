import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/kost_model.dart';
import '../providers/kost_provider.dart';
import '../screens/detail_kost_screen.dart';
import 'design.dart';
import 'property.dart';

class Discovery extends StatefulWidget {
  const Discovery({super.key, this.home = false});
  final bool home;
  @override
  State<Discovery> createState() => _DiscoveryState();
}

class _DiscoveryState extends State<Discovery> {
  final controller = TextEditingController();
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<KostProvider>();
    final home = widget.home;
    if (controller.text != p.searchQuery) {
      controller.value = TextEditingValue(
          text: p.searchQuery,
          selection: TextSelection.collapsed(offset: p.searchQuery.length));
    }
    return Scaffold(
        body: SafeArea(
            bottom: false,
            child: ReadingWidth(
                child: ListView.builder(
                    key: PageStorageKey(home ? 'catalogue' : 'search'),
                    padding: Design.inset,
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    itemCount: 1 +
                        (p.isLoading || p.filteredKosts.isEmpty
                            ? 1
                            : p.filteredKosts.length),
                    itemBuilder: (context, i) {
                      if (i == 0) {
                        return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (home) ...[
                                const Row(children: [
                                  Icon(Icons.other_houses_outlined,
                                      color: Design.green),
                                  SizedBox(width: 8),
                                  Text('Kost.in UNP', style: Design.heading)
                                ]),
                                Design.section
                              ],
                              Text(home ? 'Kost sekitar UNP' : 'Cari kost',
                                  style: Design.title),
                              Design.gap,
                              if (home)
                                Text(
                                    '${p.totalKost} kost  ·  ${p.totalFavorit} favorit',
                                    style: Design.meta),
                              const SizedBox(height: 16),
                              Row(children: [
                                Expanded(
                                    child: TextField(
                                        controller: controller,
                                        onChanged: p.setSearchQuery,
                                        textInputAction: TextInputAction.search,
                                        decoration: InputDecoration(
                                            labelText: 'Nama atau alamat',
                                            prefixIcon:
                                                const Icon(Icons.search),
                                            suffixIcon: p.searchQuery.isEmpty
                                                ? null
                                                : IconButton(
                                                    onPressed: p.clearSearch,
                                                    tooltip: 'Hapus pencarian',
                                                    icon: const Icon(
                                                        Icons.close))))),
                                const SizedBox(width: 8),
                                IconButton.filledTonal(
                                    tooltip: 'Filter kost',
                                    onPressed: () {
                                      FocusScope.of(context).unfocus();
                                      showFilters(context);
                                    },
                                    icon: Icon(p.isFilterActive
                                        ? Icons.filter_alt
                                        : Icons.tune))
                              ]),
                              if (home) ...[
                                Design.gap,
                                SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: TypeChoices(p))
                              ],
                              if (p.isFilterActive)
                                Wrap(
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    children: [
                                      Text(
                                          [
                                            if (p.filterTipe != 'semua')
                                              p.filterTipe ==
                                                      'belum_dikonfirmasi'
                                                  ? 'Tipe kos belum diketahui'
                                                  : p.filterTipe,
                                            if (p.maxHarga < 5000000)
                                              '≤ Rp ${formatRupiah(p.maxHarga)}',
                                            if (p.maxJarak < 15)
                                              '≤ ${p.maxJarak} km',
                                            if (!p.includeUnknownPrices)
                                              'Harga diketahui',
                                            ...p.filterFasilitas
                                          ].join(' · '),
                                          style: Design.meta),
                                      TextButton(
                                          onPressed: p.resetFilters,
                                          child: const Text('Reset filter'))
                                    ]),
                              Design.section,
                              Text('${p.filteredKosts.length} kost ditemukan',
                                  style: Design.heading),
                              const SizedBox(height: 12)
                            ]);
                      }
                      if (p.isLoading) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (p.filteredKosts.isEmpty) {
                        return Column(children: [
                          Design.section,
                          const Text('Tidak ada kost yang cocok',
                              style: Design.heading),
                          TextButton(
                              onPressed: p.resetFilters,
                              child: const Text('Reset pencarian dan filter'))
                        ]);
                      }
                      final k = p.filteredKosts[i - 1];
                      return PropertyRow(
                          kost: k,
                          featured: home,
                          open: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => DetailKostScreen(kost: k))),
                          favorite: () => p.toggleFavorit(k));
                    }))));
  }
}

class TypeChoices extends StatelessWidget {
  const TypeChoices(this.p, {super.key});
  final KostProvider p;
  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 4, children: [
        for (final (type, label) in const [
          ('semua', 'Semua'),
          ('putra', 'Putra'),
          ('putri', 'Putri'),
          ('campur', 'Campur'),
          ('belum_dikonfirmasi', 'Tipe kos belum diketahui'),
        ])
          ChoiceChip(
              showCheckmark: false,
              label: Text(label),
              selected: p.filterTipe == type,
              onSelected: (_) => p.setFilterTipe(type))
      ]);
}

void showFilters(BuildContext context) {
  showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (ctx) {
        final p = ctx.watch<KostProvider>();
        return SafeArea(
            top: false,
            child: SingleChildScrollView(
                padding: Design.inset,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Filter kost', style: Design.title),
                      Design.section,
                      const Text('Tipe kost', style: Design.heading),
                      TypeChoices(p),
                      Design.section,
                      Text(
                          'Harga bulanan maksimal · Rp ${formatRupiah(p.maxHarga)}',
                          style: Design.heading),
                      Slider(
                          value: p.maxHarga,
                          min: 500000,
                          max: 5000000,
                          divisions: 45,
                          onChanged: p.setMaxHarga),
                      CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        title: const Text(
                            'Sertakan harga bulanan yang belum diketahui'),
                        value: p.includeUnknownPrices,
                        onChanged: (value) {
                          if (value != null) {
                            p.setIncludeUnknownPrices(value);
                          }
                        },
                      ),
                      Text(
                          'Jarak maksimal · ± ${p.maxJarak.toStringAsFixed(1)} km garis lurus',
                          style: Design.heading),
                      Slider(
                          value: p.maxJarak,
                          min: 1,
                          max: 15,
                          divisions: 28,
                          onChanged: p.setMaxJarak),
                      const Text('Fasilitas', style: Design.heading),
                      Wrap(spacing: 8, children: [
                        for (final f in [
                          'WiFi',
                          'AC',
                          'Kamar mandi dalam',
                          'Dapur',
                          'Parkir',
                          'CCTV',
                          'Kulkas',
                          'Kipas angin',
                          'TV'
                        ])
                          FilterChip(
                              label: Text(f),
                              selected: p.filterFasilitas.contains(f),
                              onSelected: (_) => p.toggleFilterFasilitas(f))
                      ]),
                      Design.section,
                      FilledButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: Text('Lihat ${p.filteredKosts.length} kost')),
                      TextButton(
                          onPressed: p.resetFilters,
                          child: const Text('Reset semua'))
                    ])));
      });
}
