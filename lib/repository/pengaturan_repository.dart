import 'package:shared_preferences/shared_preferences.dart';

const String kKeyNamaKader = 'nama_kader';
const String kKeyWilayah = 'wilayah_tugas';
const String kKeyNoHp = 'no_hp_kader';
const String kKeyTemaGelap = 'tema_gelap';

/// Penyimpanan pasangan key-value untuk pengaturan kecil aplikasi.
class PengaturanRepository {
  Future<Map<String, String>> ambilProfil() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'namaKader': prefs.getString(kKeyNamaKader) ?? '',
      'wilayah': prefs.getString(kKeyWilayah) ?? '',
      'noHp': prefs.getString(kKeyNoHp) ?? '',
    };
  }

  Future<void> simpanProfil({
    required String namaKader,
    required String wilayah,
    String noHp = '',
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(kKeyNamaKader, namaKader.trim());
    await prefs.setString(kKeyWilayah, wilayah.trim());
    await prefs.setString(kKeyNoHp, noHp.trim());
  }

  Future<bool> ambilTemaGelap() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(kKeyTemaGelap) ?? false;
  }

  Future<void> simpanTemaGelap(bool gelap) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kKeyTemaGelap, gelap);
  }

  /// Menghapus profil/sesi tanpa menghapus pilihan tema pengguna.
  Future<void> hapusProfil() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kKeyNamaKader);
    await prefs.remove(kKeyWilayah);
    await prefs.remove(kKeyNoHp);
  }

  Future<void> hapusNamaKader() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(kKeyNamaKader);
  }
}
