import 'package:flutter/material.dart';
import '../models/kost_model.dart';
import 'design.dart';

class PropertyPhoto extends StatelessWidget {
  const PropertyPhoto(this.kost, {super.key, this.fit = BoxFit.cover});
  final BoxFit fit;
  final KostModel kost;
  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(
        color: Color(0xffeaf0ec),
        child: Center(
            child: Icon(Icons.image_not_supported_outlined,
                size: 28, color: Design.muted)));
    final path = kost.foto.firstOrNull;
    return Semantics(
        label: 'Foto ${kost.nama}',
        child: LayoutBuilder(builder: (context, size) {
          if (path == null || path.isEmpty) return fallback;
          final width = (size.maxWidth * MediaQuery.devicePixelRatioOf(context))
              .ceil()
              .clamp(1, 1440);
          final ImageProvider<Object> source =
              path.startsWith('https://') || path.startsWith('http://')
                  ? NetworkImage(path)
                  : AssetImage(path);
          return Image(
              image: ResizeImage(source, width: width),
              fit: fit,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (_, e, s) => fallback,
              frameBuilder: (_, child, frame, sync) =>
                  sync || frame != null ? child : fallback);
        }));
  }
}

class FavoriteAction extends StatelessWidget {
  const FavoriteAction(this.saved, this.action, {super.key});
  final bool saved;
  final VoidCallback action;
  @override
  Widget build(BuildContext context) => IconButton(
      tooltip: saved ? 'Hapus dari favorit' : 'Simpan ke favorit',
      onPressed: action,
      icon: Icon(saved ? Icons.favorite : Icons.favorite_border,
          color: Design.green));
}

class PropertyRow extends StatelessWidget {
  const PropertyRow(
      {super.key,
      required this.kost,
      required this.open,
      required this.favorite,
      this.featured = false});
  final KostModel kost;
  final VoidCallback open, favorite;
  final bool featured;
  @override
  Widget build(BuildContext context) {
    final details =
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(kost.nama,
          style: Design.heading, maxLines: 2, overflow: TextOverflow.ellipsis),
      const SizedBox(height: 4),
      RentLabel(kost),
      Design.gap,
      Text(kost.alamat,
          style: Design.meta, maxLines: 2, overflow: TextOverflow.ellipsis),
      Text('${categoryLabel(kost)} · ${kost.jarakFormatted}',
          style: Design.meta),
      if (featured && kost.fasilitas.isNotEmpty) ...[
        Design.gap,
        Text(kost.fasilitas.take(3).join(' · '),
            maxLines: 2, overflow: TextOverflow.ellipsis, style: Design.meta)
      ]
    ]);
    final star = FavoriteAction(kost.isFavorit, favorite);
    return Card(
        margin: EdgeInsets.only(bottom: featured ? 20 : 12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
            onTap: open,
            child: featured
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                        AspectRatio(
                            aspectRatio: 16 / 9, child: PropertyPhoto(kost)),
                        Padding(
                            padding: Design.inset,
                            child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [Expanded(child: details), star]))
                      ])
                : LayoutBuilder(builder: (context, size) {
                    final width = size.maxWidth >= 344 ? 100.0 : 88.0;
                    return Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Column(children: [
                                SizedBox.square(
                                    dimension: width,
                                    child: ClipRRect(
                                        borderRadius: Design.radius,
                                        child: PropertyPhoto(kost))),
                                star
                              ]),
                              const SizedBox(width: 12),
                              Expanded(child: details)
                            ]));
                  })));
  }
}

String categoryLabel(KostModel k) =>
    k.tipe == 'belum_dikonfirmasi' ? 'Tipe kos belum diketahui' : k.tipeLabel;

class RentLabel extends StatelessWidget {
  const RentLabel(this.kost, {super.key, this.detailed = false});
  final KostModel kost;
  final bool detailed;
  @override
  Widget build(BuildContext context) {
    final known = kost.hargaBulananMinimum != null;
    final label = kost.hargaFormatted;
    final extra = label.split(' · ').skip(1).join(' · ');
    final periods = label.contains('harian') && label.contains('mingguan');
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(known ? label : 'Hubungi pemilik', style: Design.price),
      if (!known && periods)
        const Text('Sewa harian & mingguan', style: Design.meta),
      if (!known &&
          detailed &&
          extra.isNotEmpty &&
          (!periods || extra.contains('Rp')))
        Text(extra, style: Design.meta)
    ]);
  }
}
