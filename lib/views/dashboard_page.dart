import 'package:flutter/material.dart';

import '../models/pemeriksaan.dart';
import '../repository/pemeriksaan_repository.dart';
import '../repository/pengaturan_repository.dart';
import 'counter_wadah_page.dart';
import 'latihan_shared_preferences_page.dart';
import 'detail_page.dart';
import 'pengaturan_page.dart';
import 'form_page.dart'; // <-- Pastikan import form_page.dart sudah ada di sini

class DashboardPage extends StatefulWidget {
  const DashboardPage({
    super.key,
    required this.gelap,
    required this.onGelapChanged,
  });

  final bool gelap;
  final ValueChanged<bool> onGelapChanged;

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final PemeriksaanRepository _repository = PemeriksaanRepository();
  final PengaturanRepository _pengaturan = PengaturanRepository();
  final TextEditingController _searchCtrl = TextEditingController();

  List<Pemeriksaan> _dataList = [];
  List<Pemeriksaan> _hasilCari = [];
  String _filterStatus = 'Semua';
  String _namaKader = '';
  String _wilayah = '';
  bool _isLoading = true;
  String? _pesanError;
  int _nomorPermintaanCari = 0;

  @override
  void initState() {
    super.initState();
    _inisialisasiData();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _inisialisasiData({bool tampilkanLoading = true}) async {
    if (tampilkanLoading && mounted) {
      setState(() {
        _isLoading = true;
        _pesanError = null;
      });
    }

    try {
      final profil = await _pengaturan.ambilProfil();
      final dataDb = await _repository.semua();
      if (!mounted) return;

      setState(() {
        _namaKader = (profil['namaKader'] ?? '').isEmpty
            ? 'Kader Jumantik'
            : profil['namaKader']!;
        _wilayah = (profil['wilayah'] ?? '').isEmpty
            ? 'Wilayah Binaan'
            : profil['wilayah']!;
        _dataList = dataDb;
        _isLoading = false;
        _pesanError = null;
      });
      await _cariData(_searchCtrl.text, tampilkanPerubahan: false);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _pesanError = 'Data tidak dapat dimuat:\n$e';
      });
    }
  }

  Future<void> _cariData(
    String keyword, {
    bool tampilkanPerubahan = true,
  }) async {
    final nomorPermintaan = ++_nomorPermintaanCari;
    final kata = keyword.trim();
    try {
      final hasil = kata.isEmpty ? _dataList : await _repository.cari(kata);
      if (!mounted || nomorPermintaan != _nomorPermintaanCari) return;
      if (tampilkanPerubahan) {
        setState(() => _hasilCari = hasil);
      } else {
        _hasilCari = hasil;
      }
    } catch (e) {
      if (!mounted || nomorPermintaan != _nomorPermintaanCari) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Pencarian gagal: $e')));
    }
  }

  List<Pemeriksaan> get _filteredData {
    if (_filterStatus == 'Positif') {
      return _hasilCari.where((e) => e.positif).toList();
    }
    if (_filterStatus == 'Aman') {
      return _hasilCari.where((e) => !e.positif).toList();
    }
    return _hasilCari;
  }

  Future<void> _tambahLaporan() async {
    // PERBAIKAN UTAMA: Mengganti pushNamed dengan MaterialPageRoute agar aman di Flutter Web
    final berhasil = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const FormPage(awal: null)),
    );

    if (!mounted) return;

    if (berhasil == true) {
      await _inisialisasiData(tampilkanLoading: false);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Laporan pemeriksaan berhasil ditambahkan.'),
        ),
      );
    }
  }

  Future<void> _konfirmasiHapus(Pemeriksaan p) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Catatan Ini?'),
        content: Text(
          'Data pemeriksaan rumah milik "${p.pemilik}" akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (!mounted || konfirmasi != true || p.id == null) return;
    try {
      final terhapus = await _repository.hapus(p.id!);
      if (!mounted) return;
      await _inisialisasiData(tampilkanLoading: false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            terhapus > 0 ? 'Data berhasil dihapus.' : 'Data tidak ditemukan.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Data gagal dihapus: $e')));
    }
  }

  Future<void> _bukaDetail(Pemeriksaan item) async {
    final berubah = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => DetailPage(data: item)),
    );
    if (!mounted) return;
    if (berubah == true) {
      await _inisialisasiData(tampilkanLoading: false);
    }
  }

  Future<void> _bukaPengaturan() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PengaturanPage(
          gelap: widget.gelap,
          onGelapChanged: widget.onGelapChanged,
        ),
      ),
    );
    if (!mounted) return;
    await _inisialisasiData(tampilkanLoading: false);
  }

  Future<void> _bukaPenghitung() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CounterWadahPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _dataList.length;
    final positif = _dataList.where((e) => e.positif).length;
    final abj = total == 0 ? 100.0 : ((total - positif) / total) * 100;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Halo, $_namaKader',
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Text(
              'Area: $_wilayah',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.calculate_outlined),
            tooltip: 'Penghitung Wadah (JS 7)',
            onPressed: _bukaPenghitung,
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Pengaturan',
            onPressed: _bukaPengaturan,
          ),
          PopupMenuButton<String>(
            tooltip: 'Menu lainnya',
            onSelected: (value) async {
              if (value == 'refresh') {
                await _inisialisasiData();
              } else if (value == 'latihan') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LatihanSharedPreferencesPage(),
                  ),
                );
              } else if (value == 'logout') {
                await _pengaturan.hapusProfil();
                if (!mounted) return;
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/',
                  (route) => false,
                );
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'refresh', child: Text('Muat ulang data')),
              PopupMenuItem(
                value: 'latihan',
                child: Text('Latihan Shared Preferences'),
              ),
              PopupMenuItem(value: 'logout', child: Text('Keluar / Logout')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tambahLaporan,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Laporan'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _pesanError != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 56,
                      color: Colors.red,
                    ),
                    const SizedBox(height: 12),
                    Text(_pesanError!, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _inisialisasiData,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    elevation: 3,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildKotakStat('Total Rumah', '$total', Colors.blue),
                          _buildKotakStat(
                            'Positif Jentik',
                            '$positif',
                            Colors.red,
                          ),
                          _buildKotakStat(
                            'Nilai ABJ',
                            '${abj.toStringAsFixed(1)}%',
                            abj >= 95 ? Colors.green : Colors.orange,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: _cariData,
                    decoration: InputDecoration(
                      hintText: 'Cari nama pemilik atau alamat...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                _searchCtrl.clear();
                                _cariData('');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: 8,
                      children: ['Semua', 'Aman', 'Positif'].map((kategori) {
                        return ChoiceChip(
                          label: Text(kategori),
                          selected: _filterStatus == kategori,
                          onSelected: (_) =>
                              setState(() => _filterStatus = kategori),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: _filteredData.isEmpty
                        ? _dataKosongWidget()
                        : ListView.builder(
                            itemCount: _filteredData.length,
                            itemBuilder: (context, index) {
                              final item = _filteredData[index];
                              return Card(
                                margin: const EdgeInsets.symmetric(vertical: 6),
                                child: ListTile(
                                  leading: CircleAvatar(
                                    backgroundColor: item.positif
                                        ? Colors.red.shade100
                                        : Colors.green.shade100,
                                    child: Icon(
                                      item.positif
                                          ? Icons.warning_amber_rounded
                                          : Icons.check_circle_outline,
                                      color: item.positif
                                          ? Colors.red
                                          : Colors.green,
                                    ),
                                  ),
                                  title: Text(
                                    item.pemilik,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${item.alamat} • ${item.jumlahWadah} Wadah Air',
                                  ),
                                  trailing: IconButton(
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.grey,
                                    ),
                                    tooltip: 'Hapus laporan',
                                    onPressed: () => _konfirmasiHapus(item),
                                  ),
                                  onTap: () => _bukaDetail(item),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildKotakStat(String label, String nilai, Color warna) {
    return Expanded(
      child: Column(
        children: [
          Text(
            nilai,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: warna,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
        ],
      ),
    );
  }

  Widget _dataKosongWidget() {
    final adaKata = _searchCtrl.text.trim().isNotEmpty;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.folder_open_outlined, size: 64, color: Colors.grey),
          const SizedBox(height: 8),
          Text(
            adaKata
                ? 'Data tidak ditemukan untuk pencarian ini.'
                : _filterStatus != 'Semua'
                ? 'Tidak ada data dengan status $_filterStatus.'
                : 'Belum ada data pemeriksaan tercatat.',
            textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
