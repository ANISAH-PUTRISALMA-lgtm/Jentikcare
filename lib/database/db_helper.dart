import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';
import '../models/pemeriksaan.dart';

class DbHelper {
  DbHelper._();
  static final DbHelper instance = DbHelper._();
  static Database? _db;
  static Future<Database>? _opening;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _opening ??= _initDb();
    try {
      _db = await _opening!;
      return _db!;
    } finally {
      _opening = null;
    }
  }

  Future<Database> _initDb() async {
    Future<void> buatTabel(Database db) async {
      await db.execute('''
        CREATE TABLE pemeriksaan (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          pemilik TEXT NOT NULL,
          alamat TEXT NOT NULL,
          jumlahWadah INTEGER NOT NULL,
          positif INTEGER NOT NULL,
          namaKader TEXT NOT NULL,
          catatan TEXT,
          tanggalPemeriksaan TEXT NOT NULL
        )
      ''');
    }

    if (kIsWeb) {
      // Pada web, nama database adalah nama relatif/identifier IndexedDB,
      // bukan path file pada filesystem.
      return openDatabase(
        'jentikcare_pro.db',
        version: 1,
        onCreate: (db, version) async => buatTabel(db),
      );
    }

    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'jentikcare_pro.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async => buatTabel(db),
    );
  }

  static const String _webKey = 'jentikcare_pemeriksaan_web';

  Future<List<Pemeriksaan>> _getWebData() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_webKey);
    if (jsonString == null || jsonString.isEmpty) return [];

    final list = jsonDecode(jsonString) as List;
    return list
        .map(
          (item) => Pemeriksaan.fromMap(Map<String, dynamic>.from(item as Map)),
        )
        .toList();
  }

  Future<void> _setWebData(List<Pemeriksaan> data) async {
    final prefs = await SharedPreferences.getInstance();
    final list = data.map((item) => item.toMap()).toList();
    await prefs.setString(_webKey, jsonEncode(list));
  }

  // CREATE
  Future<int> insertPemeriksaan(Pemeriksaan p) async {
    if (kIsWeb) {
      final data = await _getWebData();
      final nextId = data.isEmpty
          ? 1
          : (data.map((item) => item.id ?? 0).reduce((a, b) => a > b ? a : b) +
                1);
      data.insert(0, p.copyWith(id: nextId));
      await _setWebData(data);
      return nextId;
    }

    final db = await database;
    return db.insert('pemeriksaan', p.toMap());
  }

  // READ ALL
  Future<List<Pemeriksaan>> getAllPemeriksaan() async {
    if (kIsWeb) {
      final data = await _getWebData();
      data.sort((a, b) => b.tanggalPemeriksaan.compareTo(a.tanggalPemeriksaan));
      return data;
    }

    final db = await database;
    final rows = await db.query(
      'pemeriksaan',
      orderBy: 'tanggalPemeriksaan DESC',
    );
    return rows.map(Pemeriksaan.fromMap).toList();
  }

  // SEARCH BY KATA KUNCI
  Future<List<Pemeriksaan>> searchPemeriksaan(String keyword) async {
    if (kIsWeb) {
      final q = keyword.toLowerCase();
      final data = await _getWebData();
      final hasil = data.where((item) {
        return item.pemilik.toLowerCase().contains(q) ||
            item.alamat.toLowerCase().contains(q);
      }).toList();
      hasil.sort(
        (a, b) => b.tanggalPemeriksaan.compareTo(a.tanggalPemeriksaan),
      );
      return hasil;
    }

    final db = await database;
    final rows = await db.query(
      'pemeriksaan',
      where: 'pemilik LIKE ? OR alamat LIKE ?',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'tanggalPemeriksaan DESC',
    );
    return rows.map(Pemeriksaan.fromMap).toList();
  }

  // UPDATE
  Future<int> updatePemeriksaan(Pemeriksaan p) async {
    if (kIsWeb) {
      final data = await _getWebData();
      final index = data.indexWhere((item) => item.id == p.id);
      if (index == -1) return 0;
      data[index] = p;
      await _setWebData(data);
      return 1;
    }

    final db = await database;
    return db.update(
      'pemeriksaan',
      p.toMap(),
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }

  // DELETE
  Future<int> deletePemeriksaan(int id) async {
    if (kIsWeb) {
      final data = await _getWebData();
      final before = data.length;
      data.removeWhere((item) => item.id == id);
      await _setWebData(data);
      return before - data.length;
    }

    final db = await database;
    return db.delete('pemeriksaan', where: 'id = ?', whereArgs: [id]);
  }

  // HITUNG TOTAL BARIS
  Future<int> hitungPemeriksaan() async {
    if (kIsWeb) return (await _getWebData()).length;

    final db = await database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) AS total FROM pemeriksaan',
    );
    return Sqflite.firstIntValue(result) ?? 0;
  }

  /// Alias untuk kompatibilitas dengan pemanggilan lama di proyek.
  Future<int> countData() => hitungPemeriksaan();
}
