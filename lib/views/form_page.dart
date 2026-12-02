import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/pemeriksaan.dart';
import '../repository/pemeriksaan_repository.dart';
import '../repository/pengaturan_repository.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.awal});

  /// Null berarti tambah data; berisi data berarti mode edit.
  final Pemeriksaan? awal;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  final _pemilikCtrl = TextEditingController();
  final _alamatCtrl = TextEditingController();
  final _jumlahCtrl = TextEditingController();
  final _kaderCtrl = TextEditingController();
  final _catatanCtrl = TextEditingController();
  final _repository = PemeriksaanRepository();
  final _pengaturan = PengaturanRepository();

  bool _positifJentik = false;
  bool _memuatAwal = true;
  bool _menyimpan = false;

  @override
  void initState() {
    super.initState();
    _inisialisasiForm();
  }

  Future<void> _inisialisasiForm() async {
    final awal = widget.awal;
    if (awal != null) {
      _pemilikCtrl.text = awal.pemilik;
      _alamatCtrl.text = awal.alamat;
      _jumlahCtrl.text = awal.jumlahWadah.toString();
      _kaderCtrl.text = awal.namaKader;
      _catatanCtrl.text = awal.catatan;
      _positifJentik = awal.positif;
    } else {
      final profil = await _pengaturan.ambilProfil();
      if (!mounted) return;
      _kaderCtrl.text = profil['namaKader'] ?? '';
    }

    if (!mounted) return;
    setState(() => _memuatAwal = false);
  }

  @override
  void dispose() {
    _pemilikCtrl.dispose();
    _alamatCtrl.dispose();
    _jumlahCtrl.dispose();
    _kaderCtrl.dispose();
    _catatanCtrl.dispose();
    super.dispose();
  }

  String? _wajibDiisi(String? value, String label) {
    return value == null || value.trim().isEmpty ? '$label wajib diisi' : null;
  }

  String? _validasiJumlah(String? value) {
    final angka = int.tryParse((value ?? '').trim());
    if (angka == null) return 'Jumlah harus berupa angka';
    if (angka < 0) return 'Jumlah tidak boleh negatif';
    return null;
  }

  Future<void> _simpanData() async {
    if (!_formKey.currentState!.validate() || _menyimpan) return;

    setState(() => _menyimpan = true);
    final data = Pemeriksaan(
      id: widget.awal?.id,
      pemilik: _pemilikCtrl.text.trim(),
      alamat: _alamatCtrl.text.trim(),
      jumlahWadah: int.parse(_jumlahCtrl.text.trim()),
      positif: _positifJentik,
      namaKader: _kaderCtrl.text.trim(),
      catatan: _catatanCtrl.text.trim(),
      tanggalPemeriksaan: widget.awal?.tanggalPemeriksaan ?? DateTime.now(),
    );

    try {
      if (widget.awal == null) {
        await _repository.tambah(data);
      } else {
        final jumlahBerubah = await _repository.ubah(data);
        if (jumlahBerubah == 0) {
          throw StateError('Data pemeriksaan tidak ditemukan untuk diperbarui.');
        }
      }

      final jumlahData = await _repository.hitung();
      debugPrint('Total data pemeriksaan tersimpan: $jumlahData');

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Data gagal disimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final editMode = widget.awal != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(editMode ? 'Ubah Data Pemeriksaan' : 'Form Laporan Jentik'),
      ),
      body: _memuatAwal
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _pemilikCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pemilik Rumah',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    validator: (v) => _wajibDiisi(v, 'Nama pemilik'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _alamatCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alamat / RT / RW',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.home),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) {
                        return 'Alamat wajib diisi';
                      }
                      if (v.trim().length < 5) {
                        return 'Alamat minimal 5 karakter';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _jumlahCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Jumlah Tempat Penampungan Air',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.water),
                    ),
                    validator: _validasiJumlah,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _kaderCtrl,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(
                      labelText: 'Nama Petugas / Kader',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.badge),
                    ),
                    validator: (v) => _wajibDiisi(v, 'Nama kader'),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _catatanCtrl,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Catatan Lapangan (Opsional)',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.note_alt_outlined),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Ditemukan Jentik Nyamuk?'),
                    subtitle: const Text('Aktifkan jika wadah positif jentik'),
                    value: _positifJentik,
                    onChanged: (v) => setState(() => _positifJentik = v),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    height: 50,
                    child: FilledButton.icon(
                      onPressed: _menyimpan ? null : _simpanData,
                      icon: _menyimpan
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        _menyimpan
                            ? 'MENYIMPAN...'
                            : editMode
                                ? 'SIMPAN PERUBAHAN'
                                : 'KIRIM LAPORAN',
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
