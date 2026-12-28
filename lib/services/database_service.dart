import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../data/kost_catalog.dart';
import '../models/kost_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;
  final Map<int, KostPresentationData> _presentationById = {};

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDatabase();
    return _db!;
  }

  // ── Init ─────────────────────────────────────────────────────────────────

  Future<Database> _initDatabase() async {
    // Desktop / unit-test support via sqflite_common_ffi
    if (!kIsWeb &&
        (Platform.isLinux || Platform.isWindows || Platform.isMacOS)) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'kostin_unp.db');

    final db = await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
    await _syncCatalog(db);
    return db;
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
  }

  Future<void> _syncCatalog(Database db) async {
    final presentationById = <int, KostPresentationData>{};
    await db.transaction((txn) async {
      for (final entry in kostCatalog) {
        final existing = await txn.query(
          'kosts',
          where: 'nama = ?',
          whereArgs: [entry.nama],
        );

        if (existing.isEmpty) {
          final id = await txn.insert('kosts', entry.toModel().toMap());
          presentationById[id] = entry.presentation;
          continue;
        }

        for (final row in existing) {
          final id = row['id'] as int;
          final isFavorit = (row['is_favorit'] as int? ?? 0) == 1;
          await txn.update(
            'kosts',
            entry.toModel(id: id, isFavorit: isFavorit).toMap(),
            where: 'id = ?',
            whereArgs: [id],
          );
          presentationById[id] = entry.presentation;
        }
      }
    });

    _presentationById
      ..clear()
      ..addAll(presentationById);
  }

  // ── CRUD ─────────────────────────────────────────────────────────────────

  Future<List<KostModel>> getAllKosts() async {
    final db = await database;
    final maps = await db.query('kosts', orderBy: 'nama COLLATE NOCASE ASC');
    return maps.where(_isVisible).map(_toModel).toList();
  }

  Future<KostModel?> getKostById(int id) async {
    final db = await database;
    final maps = await db.query('kosts', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    if (!_isVisible(maps.first)) return null;
    return _toModel(maps.first);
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
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return maps.where(_isVisible).map(_toModel).toList();
  }

  /// Cari berdasarkan nama atau alamat (case-insensitive).
  Future<List<KostModel>> searchKosts(String query) async {
    final db = await database;
    final maps = await db.query(
      'kosts',
      where: 'LOWER(nama) LIKE ? OR LOWER(alamat) LIKE ?',
      whereArgs: ['%${query.toLowerCase()}%', '%${query.toLowerCase()}%'],
      orderBy: 'nama COLLATE NOCASE ASC',
    );
    return maps.where(_isVisible).map(_toModel).toList();
  }

  bool _isVisible(Map<String, Object?> row) =>
      !legacyDemoNames.contains(row['nama']);

  KostModel _toModel(Map<String, Object?> row) => KostModel.fromMap(
        row,
        presentation: _presentationById[row['id'] as int],
      );
}
