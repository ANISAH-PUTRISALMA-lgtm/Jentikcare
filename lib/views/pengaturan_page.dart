import 'package:flutter/material.dart';

import '../repository/pengaturan_repository.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({
    super.key,
    required this.gelap,
    required this.onGelapChanged,
  });

  final bool gelap;
  final ValueChanged<bool> onGelapChanged;

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  final _formKey = GlobalKey<FormState>();
  final _namaCtrl = TextEditingController();
  final _wilayahCtrl = TextEditingController();
  final _hpCtrl = TextEditingController();
  final _repository = PengaturanRepository();
  bool _memuat = true;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _muatData();
  }

  Future<void> _muatData() async {
    final profil = await _repository.ambilProfil();
    if (!mounted) return;
    setState(() {
      _namaCtrl.text = profil['namaKader'] ?? '';
      _wilayahCtrl.text = profil['wilayah'] ?? '';
      _hpCtrl.text = profil['noHp'] ?? '';
      _memuat = false;
    });
  }

  Future<void> _simpanProfil() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;
    setState(() => _menyimpan = true);
    try {
      await _repository.simpanProfil(
        namaKader: _namaCtrl.text,
        wilayah: _wilayahCtrl.text,
        noHp: _hpCtrl.text,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil berhasil diperbarui!')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Profil gagal disimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  Future<void> _hapusNamaKader() async {
    await _repository.hapusNamaKader();
    if (!mounted) return;
    _namaCtrl.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pengaturan nama kader dihapus.')),
    );
  }

  Future<void> _keluarSesi() async {
    // Jangan gunakan prefs.clear(): pilihan tema dan preferensi lain tetap ada.
    await _repository.hapusProfil();
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    _wilayahCtrl.dispose();
    _hpCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_memuat) {
      return Scaffold(
        appBar: AppBar(title: const Text('Pengaturan & Profil')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan & Profil')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Profil Petugas',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
          ),
          const SizedBox(height: 8),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _namaCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nama Kader',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Nama kader wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _wilayahCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Wilayah Tugas',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty
                      ? 'Wilayah tugas wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _hpCtrl,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Nomor WhatsApp',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _menyimpan ? null : _simpanProfil,
                    child: Text(_menyimpan ? 'Menyimpan...' : 'Simpan Profil'),
                  ),
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: _hapusNamaKader,
                    icon: const Icon(Icons.person_remove_outlined),
                    label: const Text('Hapus pengaturan nama kader'),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 32),
          const Text(
            'Tampilan & Tema',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.teal),
          ),
          SwitchListTile(
            title: const Text('Mode Gelap (Dark Theme)'),
            value: widget.gelap,
            onChanged: widget.onGelapChanged,
          ),
          const Divider(height: 32),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
            onPressed: _keluarSesi,
            icon: const Icon(Icons.logout),
            label: const Text('Keluar Sesi (Logout)'),
          ),
        ],
      ),
    );
  }
}
