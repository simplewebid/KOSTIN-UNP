import 'package:flutter/foundation.dart';

import '../models/kost_model.dart';
import '../services/database_service.dart';

class KostProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  // ── State ─────────────────────────────────────────────────────────────────

  List<KostModel> _allKosts = [];
  List<KostModel> _filteredKosts = [];
  List<KostModel> _favorits = [];

  bool _isLoading = false;
  String _searchQuery = '';

  // Filter state
  double _maxHarga = 5000000;
  String _filterTipe = 'semua'; // 'semua' | 'putra' | 'putri' | 'campur'
  double _maxJarak = 15.0;
  List<String> _filterFasilitas = [];
  bool _includeUnknownPrices = true;

  // ── Getters ───────────────────────────────────────────────────────────────

  List<KostModel> get filteredKosts => _filteredKosts;
  List<KostModel> get favorits => _favorits;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  double get maxHarga => _maxHarga;
  String get filterTipe => _filterTipe;
  double get maxJarak => _maxJarak;
  List<String> get filterFasilitas => _filterFasilitas;
  bool get includeUnknownPrices => _includeUnknownPrices;

  int get totalKost => _allKosts.length;
  int get totalFavorit => _favorits.length;

  // ── Load ──────────────────────────────────────────────────────────────────

  Future<void> loadAllKosts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _allKosts = await _db.getAllKosts();
      _filteredKosts = List.from(_allKosts);
      _favorits = _allKosts.where((k) => k.isFavorit).toList();
    } catch (e) {
      debugPrint('Error loadAllKosts: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadFavorits() async {
    try {
      _favorits = await _db.getFavorits();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loadFavorits: $e');
    }
  }

  // ── Search ────────────────────────────────────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters();
  }

  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
  }

  // ── Filter setters ────────────────────────────────────────────────────────

  void setMaxHarga(double value) {
    _maxHarga = value;
    _applyFilters();
  }

  void setFilterTipe(String tipe) {
    _filterTipe = tipe;
    _applyFilters();
  }

  void setMaxJarak(double value) {
    _maxJarak = value;
    _applyFilters();
  }

  void setIncludeUnknownPrices(bool value) {
    _includeUnknownPrices = value;
    _applyFilters();
  }

  void toggleFilterFasilitas(String fasilitas) {
    if (_filterFasilitas.contains(fasilitas)) {
      _filterFasilitas.remove(fasilitas);
    } else {
      _filterFasilitas.add(fasilitas);
    }
    _applyFilters();
  }

  void resetFilters() {
    _maxHarga = 5000000;
    _filterTipe = 'semua';
    _maxJarak = 15.0;
    _filterFasilitas = [];
    _includeUnknownPrices = true;
    _searchQuery = '';
    _filteredKosts = List.from(_allKosts);
    notifyListeners();
  }

  bool get isFilterActive =>
      _maxHarga < 5000000 ||
      _filterTipe != 'semua' ||
      _maxJarak < 15.0 ||
      _filterFasilitas.isNotEmpty ||
      !_includeUnknownPrices;

  // ── Internal filter logic ─────────────────────────────────────────────────

  void _applyFilters() {
    _filteredKosts = _allKosts.where((kost) {
      // Search query
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchNama = kost.nama.toLowerCase().contains(q);
        final matchAlamat = kost.alamat.toLowerCase().contains(q);
        if (!matchNama && !matchAlamat) return false;
      }

      // Harga
      final monthlyPrice = kost.hargaBulananMinimum;
      if (monthlyPrice == null) {
        if (!_includeUnknownPrices) return false;
      } else if (monthlyPrice > _maxHarga) {
        return false;
      }

      // Tipe
      if (_filterTipe != 'semua' && kost.tipe != _filterTipe) return false;

      // Jarak
      if (kost.jarak > _maxJarak) return false;

      // Fasilitas (harus punya SEMUA fasilitas yang dipilih)
      if (_filterFasilitas.isNotEmpty) {
        for (final f in _filterFasilitas) {
          if (!kost.fasilitas.any(
            (value) => value.toLowerCase().contains(f.toLowerCase()),
          )) {
            return false;
          }
        }
      }

      return true;
    }).toList();

    notifyListeners();
  }

  // ── Favorit ───────────────────────────────────────────────────────────────

  Future<void> toggleFavorit(KostModel kost) async {
    final newValue = !kost.isFavorit;
    try {
      await _db.toggleFavorit(kost.id!, newValue);

      // Update in _allKosts list
      final idx = _allKosts.indexWhere((k) => k.id == kost.id);
      if (idx != -1) {
        _allKosts[idx] = kost.copyWith(isFavorit: newValue);
      }

      // Update in _filteredKosts list
      final fidx = _filteredKosts.indexWhere((k) => k.id == kost.id);
      if (fidx != -1) {
        _filteredKosts[fidx] = kost.copyWith(isFavorit: newValue);
      }

      // Rebuild favorit list
      _favorits = _allKosts.where((k) => k.isFavorit).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Error toggleFavorit: $e');
    }
  }

  bool isFavorit(int id) => _favorits.any((k) => k.id == id);

  // ── CRUD ──────────────────────────────────────────────────────────────────

  Future<void> addKost(KostModel kost) async {
    await _db.insertKost(kost);
    await loadAllKosts();
  }

  Future<void> updateKost(KostModel kost) async {
    await _db.updateKost(kost);
    await loadAllKosts();
  }

  Future<void> deleteKost(int id) async {
    await _db.deleteKost(id);
    await loadAllKosts();
  }
}
