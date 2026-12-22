import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../models/kost_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<Database> _initDatabase() async {
    // Desktop / unit-test support via sqflite_common_ffi
    if (!kIsWeb && (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kostin_unp.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE kosts (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        nama        TEXT    NOT NULL,
        alamat      TEXT    NOT NULL,
        harga       REAL    NOT NULL,
        jarak       REAL    NOT NULL,
        fasilitas   TEXT    NOT NULL,
        foto        TEXT    NOT NULL,
        latitude    REAL    NOT NULL,
        longitude   REAL    NOT NULL,
        tipe        TEXT    NOT NULL,
        rating      REAL    NOT NULL,
        deskripsi   TEXT    NOT NULL,
        is_favorit  INTEGER NOT NULL DEFAULT 0
      )
    ''');

    // Seed 10 kost dummy sekitar UNP Padang
    for (final kost in _seedData) {
      await db.insert('kosts', kost.toMap());
    }
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────

  Future<List<KostModel>> getAllKosts() async {
    final db = await database;
    final maps = await db.query('kosts', orderBy: 'rating DESC');
    return maps.map(KostModel.fromMap).toList();
  }

  Future<KostModel?> getKostById(int id) async {
    final db = await database;
    final maps = await db.query('kosts', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return KostModel.fromMap(maps.first);
  }

  Future<int> insertKost(KostModel kost) async {
    final db = await database;
    return db.insert(
      'kosts',
      kost.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateKost(KostModel kost) async {
    final db = await database;
    return db.update(
      'kosts',
      kost.toMap(),
      where: 'id = ?',
      whereArgs: [kost.id],
    );
  }

  Future<int> deleteKost(int id) async {
    final db = await database;
    return db.delete('kosts', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> toggleFavorit(int id, bool isFavorit) async {
    final db = await database;
    await db.update(
      'kosts',
      {'is_favorit': isFavorit ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<KostModel>> getFavorits() async {
    final db = await database;
    final maps = await db.query(
      'kosts',
      where: 'is_favorit = ?',
      whereArgs: [1],
      orderBy: 'nama ASC',
    );
    return maps.map(KostModel.fromMap).toList();
  }

  /// Cari berdasarkan nama atau alamat (case-insensitive).
  Future<List<KostModel>> searchKosts(String query) async {
    final db = await database;
    final maps = await db.query(
      'kosts',
      where: 'LOWER(nama) LIKE ? OR LOWER(alamat) LIKE ?',
      whereArgs: ['%${query.toLowerCase()}%', '%${query.toLowerCase()}%'],
      orderBy: 'rating DESC',
    );
    return maps.map(KostModel.fromMap).toList();
  }

  // ── Seed Data ─────────────────────────────────────────────────────────────

  static final List<KostModel> _seedData = [
    KostModel(
      nama: 'Kost Putri Melati',
      alamat: 'Jl. Prof. Dr. Hamka No. 12, Air Tawar Barat, Padang',
      harga: 550000,
      jarak: 0.3,
      fasilitas: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor', 'Dapur Bersama'],
      foto: ['assets/images/kost1.jpg'],
      latitude: -0.9016,
      longitude: 100.4487,
      tipe: 'putri',
      rating: 4.7,
      deskripsi:
          'Kost putri strategis dekat UNP, suasana tenang dan aman. Dilengkapi fasilitas lengkap termasuk AC dan kamar mandi dalam. Cocok untuk mahasiswi yang ingin fokus belajar.',
    ),
    KostModel(
      nama: 'Kost Putra Garuda',
      alamat: 'Jl. Gajah Mada No. 45, Air Tawar Timur, Padang',
      harga: 450000,
      jarak: 0.5,
      fasilitas: ['WiFi', 'Parkir Motor', 'Dapur Bersama', 'Laundry'],
      foto: ['assets/images/kost2.jpg'],
      latitude: -0.9025,
      longitude: 100.4501,
      tipe: 'putra',
      rating: 4.3,
      deskripsi:
          'Kost putra nyaman dengan harga terjangkau. Lokasi sangat dekat dengan kampus UNP, jalan kaki hanya 5–7 menit. Tersedia layanan laundry kiloan di sekitar area kost.',
    ),
    KostModel(
      nama: 'Kost Campur Bundo Kanduang',
      alamat: 'Jl. Andalas No. 7, Ulak Karang, Padang',
      harga: 700000,
      jarak: 0.8,
      fasilitas: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor', 'Parkir Mobil', 'CCTV'],
      foto: ['assets/images/kost3.jpg'],
      latitude: -0.9001,
      longitude: 100.4465,
      tipe: 'campur',
      rating: 4.8,
      deskripsi:
          'Kost premium dengan keamanan CCTV 24 jam. Tersedia parkir mobil untuk penghuni. Kamar luas dan bersih dengan ventilasi yang baik.',
    ),
    KostModel(
      nama: 'Kost Putri Mawar',
      alamat: 'Jl. Veteran No. 23, Air Tawar Barat, Padang',
      harga: 500000,
      jarak: 0.4,
      fasilitas: ['WiFi', 'Kamar Mandi Dalam', 'Dapur Bersama', 'Jemuran'],
      foto: ['assets/images/kost4.jpg'],
      latitude: -0.9010,
      longitude: 100.4478,
      tipe: 'putri',
      rating: 4.5,
      deskripsi:
          'Kost putri bersih dan aman dengan lingkungan yang kondusif untuk belajar. Pemilik kost ramah dan responsif terhadap kebutuhan penghuni.',
    ),
    KostModel(
      nama: 'Kost Putra Minang',
      alamat: 'Jl. Chatib Sulaiman No. 88, Ulak Karang Selatan, Padang',
      harga: 400000,
      jarak: 1.1,
      fasilitas: ['WiFi', 'Parkir Motor', 'Dapur Bersama'],
      foto: ['assets/images/kost5.jpg'],
      latitude: -0.8997,
      longitude: 100.4455,
      tipe: 'putra',
      rating: 4.1,
      deskripsi:
          'Kost putra dengan harga paling terjangkau di area UNP. Cocok untuk mahasiswa dengan budget terbatas. Lokasi dekat warung makan dan minimarket.',
    ),
    KostModel(
      nama: 'Kost Campur Harmoni',
      alamat: 'Jl. Rasuna Said No. 15, Air Tawar Barat, Padang',
      harga: 650000,
      jarak: 0.6,
      fasilitas: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor', 'Laundry', 'Dapur Bersama'],
      foto: ['assets/images/kost6.jpg'],
      latitude: -0.9022,
      longitude: 100.4492,
      tipe: 'campur',
      rating: 4.6,
      deskripsi:
          'Kost campur modern dengan desain interior yang nyaman. Tersedia layanan laundry antar jemput. Harga termasuk listrik dan air.',
    ),
    KostModel(
      nama: 'Kost Putri Anggrek',
      alamat: 'Jl. Khatib Sulaiman No. 3, Ulak Karang Utara, Padang',
      harga: 600000,
      jarak: 0.9,
      fasilitas: ['WiFi', 'AC', 'Kamar Mandi Dalam', 'Parkir Motor', 'CCTV', 'Jemuran'],
      foto: ['assets/images/kost7.jpg'],
      latitude: -0.8990,
      longitude: 100.4470,
      tipe: 'putri',
      rating: 4.4,
      deskripsi:
          'Kost putri dengan keamanan CCTV 24 jam. Kamar dilengkapi AC dan kamar mandi dalam. Suasana tenang dan jauh dari kebisingan.',
    ),
    KostModel(
      nama: 'Kost Putra Sejahtera',
      alamat: 'Jl. Adinegoro No. 5, Lubuk Buaya, Padang',
      harga: 480000,
      jarak: 1.5,
      fasilitas: ['WiFi', 'Parkir Motor', 'Parkir Mobil', 'Dapur Bersama'],
      foto: ['assets/images/kost8.jpg'],
      latitude: -0.8978,
      longitude: 100.4442,
      tipe: 'putra',
      rating: 4.0,
      deskripsi:
          'Kost putra luas dengan halaman parkir yang memadai. Tersedia parkir mobil untuk penghuni. Akses mudah ke kampus UNP menggunakan angkot atau ojek.',
    ),
    KostModel(
      nama: 'Kost Campur Griya Asri',
      alamat: 'Jl. Sudirman No. 101, Air Tawar Timur, Padang',
      harga: 750000,
      jarak: 0.7,
      fasilitas: [
        'WiFi',
        'AC',
        'Kamar Mandi Dalam',
        'Parkir Motor',
        'Parkir Mobil',
        'CCTV',
        'Dapur Bersama',
        'Laundry',
      ],
      foto: ['assets/images/kost9.jpg'],
      latitude: -0.9030,
      longitude: 100.4510,
      tipe: 'campur',
      rating: 4.9,
      deskripsi:
          'Kost premium terlengkap di sekitar UNP. Kamar full-furnished dengan AC dan kamar mandi dalam. Keamanan 24 jam dengan CCTV dan satpam. Harga sudah termasuk semua utilitas.',
    ),
    KostModel(
      nama: 'Kost Putri Cempaka',
      alamat: 'Jl. Belakang Kampus No. 8, Air Tawar Barat, Padang',
      harga: 525000,
      jarak: 0.2,
      fasilitas: ['WiFi', 'Kamar Mandi Dalam', 'Parkir Motor', 'Dapur Bersama', 'Jemuran'],
      foto: ['assets/images/kost10.jpg'],
      latitude: -0.9008,
      longitude: 100.4483,
      tipe: 'putri',
      rating: 4.6,
      deskripsi:
          'Kost putri PALING DEKAT dengan gerbang UNP, hanya 2–3 menit jalan kaki! Sangat ideal bagi yang tidak ingin bermacet-macet. Kamar bersih dengan ventilasi baik.',
    ),
  ];
}
