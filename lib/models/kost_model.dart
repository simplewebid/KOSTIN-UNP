import 'dart:convert';

class PropertyContact {
  const PropertyContact({required this.label, required this.number});

  final String label;
  final String number;
}

class FacilityGroup {
  const FacilityGroup({required this.label, required this.items});

  final String label;
  final List<String> items;
}

class KostPresentationData {
  const KostPresentationData({
    required this.priceLabel,
    this.monthlyPriceMinimum,
    this.monthlyPriceMaximum,
    required this.distanceLabel,
    required this.contacts,
    required this.mapsUrl,
    required this.facilityGroups,
  });

  final String priceLabel;
  final double? monthlyPriceMinimum;
  final double? monthlyPriceMaximum;
  final String distanceLabel;
  final List<PropertyContact> contacts;
  final String mapsUrl;
  final List<FacilityGroup> facilityGroups;
}

class KostModel {
  final int? id;
  final String nama;
  final String alamat;
  final double harga;
  final double jarak;
  final List<String> fasilitas;
  final List<String> foto;
  final double latitude;
  final double longitude;
  final String tipe; // 'putra' | 'putri' | 'campur'
  final double rating;
  final String deskripsi;
  final bool isFavorit;
  final KostPresentationData? presentation;

  const KostModel({
    this.id,
    required this.nama,
    required this.alamat,
    required this.harga,
    required this.jarak,
    required this.fasilitas,
    required this.foto,
    required this.latitude,
    required this.longitude,
    required this.tipe,
    required this.rating,
    required this.deskripsi,
    this.isFavorit = false,
    this.presentation,
  });

  // ── Serialisasi ──────────────────────────────────────────────────────────

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nama': nama,
      'alamat': alamat,
      'harga': harga,
      'jarak': jarak,
      'fasilitas': jsonEncode(fasilitas),
      'foto': jsonEncode(foto),
      'latitude': latitude,
      'longitude': longitude,
      'tipe': tipe,
      'rating': rating,
      'deskripsi': deskripsi,
      'is_favorit': isFavorit ? 1 : 0,
    };
  }

  factory KostModel.fromMap(
    Map<String, dynamic> map, {
    KostPresentationData? presentation,
  }) {
    return KostModel(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      alamat: map['alamat'] as String,
      harga: (map['harga'] as num).toDouble(),
      jarak: (map['jarak'] as num).toDouble(),
      fasilitas: List<String>.from(
        jsonDecode(map['fasilitas'] as String) as List,
      ),
      foto: List<String>.from(jsonDecode(map['foto'] as String) as List),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      tipe: map['tipe'] as String,
      rating: (map['rating'] as num).toDouble(),
      deskripsi: map['deskripsi'] as String,
      isFavorit: (map['is_favorit'] as int? ?? 0) == 1,
      presentation: presentation,
    );
  }

  KostModel copyWith({
    int? id,
    String? nama,
    String? alamat,
    double? harga,
    double? jarak,
    List<String>? fasilitas,
    List<String>? foto,
    double? latitude,
    double? longitude,
    String? tipe,
    double? rating,
    String? deskripsi,
    bool? isFavorit,
    KostPresentationData? presentation,
  }) {
    return KostModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      alamat: alamat ?? this.alamat,
      harga: harga ?? this.harga,
      jarak: jarak ?? this.jarak,
      fasilitas: fasilitas ?? this.fasilitas,
      foto: foto ?? this.foto,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      tipe: tipe ?? this.tipe,
      rating: rating ?? this.rating,
      deskripsi: deskripsi ?? this.deskripsi,
      isFavorit: isFavorit ?? this.isFavorit,
      presentation: presentation ?? this.presentation,
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  double? get hargaBulananMinimum =>
      presentation?.monthlyPriceMinimum ?? (harga > 0 ? harga : null);

  double? get hargaBulananMaksimum =>
      presentation?.monthlyPriceMaximum ?? (harga > 0 ? harga : null);

  String get hargaFormatted =>
      presentation?.priceLabel ??
      (harga > 0 ? 'Rp ${formatRupiah(harga)} / bulan' : 'Hubungi pemilik');

  String get jarakFormatted {
    if (presentation != null) return presentation!.distanceLabel;
    final distance = jarak < 1.0
        ? '${(jarak * 1000).toInt()} m'
        : '${jarak.toStringAsFixed(1)} km';
    return '± $distance dari UNP (garis lurus)';
  }

  /// Label tipe kapital, mis. "Putra"
  String get tipeLabel {
    switch (tipe) {
      case 'putra':
        return 'Putra';
      case 'putri':
        return 'Putri';
      case 'campur':
        return 'Campur';
      case 'belum_dikonfirmasi':
        return 'Belum dikonfirmasi';
      default:
        return tipe;
    }
  }

  @override
  String toString() => 'KostModel(id: $id, nama: $nama, tipe: $tipe)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is KostModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;
}

String formatRupiah(num value) => value
    .toInt()
    .toString()
    .replaceAllMapped(RegExp(r'(\d)(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.');
