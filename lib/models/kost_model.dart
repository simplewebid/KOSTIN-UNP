import 'dart:convert';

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

  factory KostModel.fromMap(Map<String, dynamic> map) {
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
    );
  }

  // ── Helpers ──────────────────────────────────────────────────────────────

  /// Harga terformat, mis. "Rp 500.000 / bulan"
  String get hargaFormatted {
    final formatted = harga
        .toInt()
        .toString()
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $formatted / bulan';
  }

  /// Jarak terformat, mis. "1.2 km" atau "800 m"
  String get jarakFormatted {
    if (jarak < 1.0) {
      return '${(jarak * 1000).toInt()} m';
    }
    return '${jarak.toStringAsFixed(1)} km';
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
