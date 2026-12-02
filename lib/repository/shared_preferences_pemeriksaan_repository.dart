import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pemeriksaan.dart';

/// Implementasi latihan JS 8: daftar objek disimpan sebagai JSON di
/// Shared Preferences. Untuk data utama JentikCare versi akhir, gunakan
/// PemeriksaanRepository yang menyimpan data terstruktur di SQLite (JS 9-10).
class SharedPreferencesPemeriksaanRepository {
  static const String _keyData = 'data_pemeriksaan_js8';

  Future<List<Pemeriksaan>> semua() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyData);
    if (raw == null || raw.isEmpty) return [];

    final decoded = jsonDecode(raw);
    if (decoded is! List) return [];

    return decoded
        .whereType<Map>()
        .map((item) => Pemeriksaan.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> _simpanSemua(List<Pemeriksaan> data) async {
    final prefs = await SharedPreferences.getInstance();
    final json = jsonEncode(data.map((item) => item.toMap()).toList());
    await prefs.setString(_keyData, json);
  }

  Future<int> tambah(Pemeriksaan data) async {
    final daftar = await semua();
    final idBerikutnya = daftar.isEmpty
        ? 1
        : daftar
                .map((item) => item.id ?? 0)
                .reduce((a, b) => a > b ? a : b) +
            1;
    daftar.insert(0, data.copyWith(id: idBerikutnya));
    await _simpanSemua(daftar);
    return idBerikutnya;
  }

  Future<int> ubah(Pemeriksaan data) async {
    if (data.id == null) return 0;
    final daftar = await semua();
    final index = daftar.indexWhere((item) => item.id == data.id);
    if (index < 0) return 0;
    daftar[index] = data;
    await _simpanSemua(daftar);
    return 1;
  }

  Future<int> hapus(int id) async {
    final daftar = await semua();
    final jumlahAwal = daftar.length;
    daftar.removeWhere((item) => item.id == id);
    if (daftar.length == jumlahAwal) return 0;
    await _simpanSemua(daftar);
    return jumlahAwal - daftar.length;
  }
}
