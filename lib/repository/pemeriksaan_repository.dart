import '../database/db_helper.dart';
import '../models/pemeriksaan.dart';

/// Repository menjadi perantara antara tampilan dan penyimpanan data.
/// Pada platform Android/iOS/desktop, data utama disimpan di SQLite.
class PemeriksaanRepository {
  PemeriksaanRepository({DbHelper? database})
      : _database = database ?? DbHelper.instance;

  final DbHelper _database;

  // CREATE
  Future<int> tambah(Pemeriksaan data) {
    return _database.insertPemeriksaan(data);
  }

  // READ
  Future<List<Pemeriksaan>> semua() {
    return _database.getAllPemeriksaan();
  }

  // READ + SEARCH
  Future<List<Pemeriksaan>> cari(String kataKunci) {
    final kata = kataKunci.trim();
    if (kata.isEmpty) return semua();
    return _database.searchPemeriksaan(kata);
  }

  // UPDATE
  Future<int> ubah(Pemeriksaan data) {
    if (data.id == null) {
      throw ArgumentError('ID pemeriksaan wajib diisi untuk mengubah data.');
    }
    return _database.updatePemeriksaan(data);
  }

  // DELETE
  Future<int> hapus(int id) {
    return _database.deletePemeriksaan(id);
  }

  // COUNT (rawQuery pada SQLite)
  Future<int> hitung() {
    return _database.hitungPemeriksaan();
  }
}
