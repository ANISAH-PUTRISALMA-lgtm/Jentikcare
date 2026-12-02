import 'package:flutter/material.dart';

import '../models/pemeriksaan.dart';
import '../repository/shared_preferences_pemeriksaan_repository.dart';

/// Halaman demonstrasi Jobsheet 8: CRUD daftar objek melalui JSON +
/// Shared Preferences. Halaman dashboard utama tetap menggunakan SQLite.
class LatihanSharedPreferencesPage extends StatefulWidget {
  const LatihanSharedPreferencesPage({super.key});

  @override
  State<LatihanSharedPreferencesPage> createState() =>
      _LatihanSharedPreferencesPageState();
}

class _LatihanSharedPreferencesPageState
    extends State<LatihanSharedPreferencesPage> {
  final _repository = SharedPreferencesPemeriksaanRepository();
  List<Pemeriksaan> _data = [];
  bool _memuat = true;
  String? _pesanError;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    try {
      final data = await _repository.semua();
      if (!mounted) return;
      setState(() {
        _data = data;
        _memuat = false;
        _pesanError = null;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _memuat = false;
        _pesanError = 'Data Shared Preferences tidak dapat dibaca: $e';
      });
    }
  }

  Future<void> _bukaForm([Pemeriksaan? awal]) async {
    final formKey = GlobalKey<FormState>();
    final pemilik = TextEditingController(text: awal?.pemilik ?? '');
    final alamat = TextEditingController(text: awal?.alamat ?? '');
    final jumlah = TextEditingController(
      text: awal?.jumlahWadah.toString() ?? '',
    );
    final kader = TextEditingController(text: awal?.namaKader ?? '');
    final catatan = TextEditingController(text: awal?.catatan ?? '');
    var positif = awal?.positif ?? false;

    final simpan = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(awal == null ? 'Tambah Data' : 'Ubah Data'),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: pemilik,
                      decoration: const InputDecoration(
                        labelText: 'Nama pemilik',
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nama pemilik wajib diisi'
                          : null,
                    ),
                    TextFormField(
                      controller: alamat,
                      decoration: const InputDecoration(labelText: 'Alamat'),
                      validator: (v) => v == null || v.trim().length < 5
                          ? 'Alamat minimal 5 karakter'
                          : null,
                    ),
                    TextFormField(
                      controller: jumlah,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Jumlah wadah',
                      ),
                      validator: (v) {
                        final value = int.tryParse(v ?? '');
                        if (value == null) return 'Jumlah harus berupa angka';
                        if (value < 0) return 'Jumlah tidak boleh negatif';
                        return null;
                      },
                    ),
                    TextFormField(
                      controller: kader,
                      decoration: const InputDecoration(
                        labelText: 'Nama kader',
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? 'Nama kader wajib diisi'
                          : null,
                    ),
                    TextFormField(
                      controller: catatan,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Ditemukan jentik'),
                      value: positif,
                      onChanged: (v) => setDialogState(() => positif = v),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );

    if (simpan == true) {
      final data = Pemeriksaan(
        id: awal?.id,
        pemilik: pemilik.text.trim(),
        alamat: alamat.text.trim(),
        jumlahWadah: int.parse(jumlah.text.trim()),
        positif: positif,
        namaKader: kader.text.trim(),
        catatan: catatan.text.trim(),
        tanggalPemeriksaan: awal?.tanggalPemeriksaan ?? DateTime.now(),
      );
      if (awal == null) {
        await _repository.tambah(data);
      } else {
        await _repository.ubah(data);
      }

      if (!mounted) return;
      await _muatData();
    }
  }

  Future<void> _hapus(Pemeriksaan item) async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus data Shared Preferences?'),
        content: Text('Data ${item.pemilik} akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || yakin != true || item.id == null) return;
    await _repository.hapus(item.id!);
    await _muatData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Latihan Shared Preferences')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _bukaForm(),
        child: const Icon(Icons.add),
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : _pesanError != null
          ? Center(child: Text(_pesanError!, textAlign: TextAlign.center))
          : _data.isEmpty
          ? const Center(
              child: Text(
                'Belum ada data latihan. Tekan tombol + untuk menambah.',
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _data.length,
              itemBuilder: (context, index) {
                final item = _data[index];
                return Card(
                  child: ListTile(
                    leading: Icon(
                      item.positif ? Icons.warning : Icons.check_circle,
                      color: item.positif ? Colors.red : Colors.green,
                    ),
                    title: Text(item.pemilik),
                    subtitle: Text(
                      '${item.alamat} • ${item.jumlahWadah} wadah',
                    ),
                    onTap: () => _bukaForm(item),
                    trailing: IconButton(
                      tooltip: 'Hapus data',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _hapus(item),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
