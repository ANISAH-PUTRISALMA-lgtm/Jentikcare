import 'package:flutter/material.dart';
import '../models/pemeriksaan.dart';
import 'form_page.dart';

class DetailPage extends StatelessWidget {
  const DetailPage({super.key, required this.data});
  final Pemeriksaan data;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pemeriksaan Rumah'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Ubah Data',
            onPressed: () async {
              final hasil = await Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => FormPage(awal: data)),
              );
              if (hasil == true && context.mounted) {
                Navigator.pop(context, true);
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Card(
          elevation: 2,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _infoItem('Nama Pemilik Rumah', data.pemilik, Icons.person),
                const Divider(height: 24),
                _infoItem('Alamat / Blok RT/RW', data.alamat, Icons.location_on),
                const Divider(height: 24),
                _infoItem('Jumlah Wadah Air', '${data.jumlahWadah} Tempat Penampungan', Icons.water_drop),
                const Divider(height: 24),
                _infoItem(
                  'Status Pemeriksaan',
                  data.positif ? 'POSITIF ADA JENTIK (Perlu PSN)' : 'BEBAS JENTIK (Aman)',
                  data.positif ? Icons.warning : Icons.verified,
                  warnaTeks: data.positif ? Colors.red : Colors.green,
                ),
                const Divider(height: 24),
                _infoItem('Catatan Lapangan', data.catatan.isEmpty ? 'Tidak ada catatan khusus.' : data.catatan, Icons.note),
                const Divider(height: 24),
                _infoItem('Petugas / Kader Pemeriksa', data.namaKader, Icons.badge),
                const Divider(height: 24),
                _infoItem(
                  'Waktu Input',
                  '${data.tanggalPemeriksaan.day}-${data.tanggalPemeriksaan.month}-${data.tanggalPemeriksaan.year} (${data.tanggalPemeriksaan.hour}:${data.tanggalPemeriksaan.minute})',
                  Icons.access_time,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _infoItem(String label, String nilai, IconData icon, {Color? warnaTeks}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Colors.teal, size: 22),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 2),
              Text(
                nilai,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: warnaTeks,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}