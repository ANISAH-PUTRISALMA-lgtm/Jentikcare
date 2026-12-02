class Pemeriksaan {
  final int? id;
  final String pemilik;
  final String alamat;
  final int jumlahWadah;
  final bool positif;
  final String namaKader;
  final String catatan;
  final DateTime tanggalPemeriksaan;

  Pemeriksaan({
    this.id,
    required this.pemilik,
    required this.alamat,
    required this.jumlahWadah,
    required this.positif,
    required this.namaKader,
    required this.catatan,
    required this.tanggalPemeriksaan,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'pemilik': pemilik,
        'alamat': alamat,
        'jumlahWadah': jumlahWadah,
        'positif': positif ? 1 : 0,
        'namaKader': namaKader,
        'catatan': catatan,
        'tanggalPemeriksaan': tanggalPemeriksaan.toIso8601String(),
      };

  factory Pemeriksaan.fromMap(Map<String, dynamic> map) {
    final statusMentah = map['positif'];
    final idMentah = map['id'];
    final jumlahMentah = map['jumlahWadah'];
    final tanggalMentah = map['tanggalPemeriksaan'];

    return Pemeriksaan(
      id: idMentah == null ? null : (idMentah as num).toInt(),
      pemilik: map['pemilik'] as String? ?? '',
      alamat: map['alamat'] as String? ?? '',
      jumlahWadah: jumlahMentah is num ? jumlahMentah.toInt() : 0,
      // Mendukung integer SQLite (0/1) dan bool pada contoh JSON JS 8.
      positif: statusMentah == true || statusMentah == 1,
      namaKader: map['namaKader'] as String? ?? '',
      catatan: map['catatan'] as String? ?? '',
      tanggalPemeriksaan: tanggalMentah is String
          ? DateTime.tryParse(tanggalMentah) ?? DateTime.now()
          : DateTime.now(),
    );
  }

  Pemeriksaan copyWith({
    int? id,
    String? pemilik,
    String? alamat,
    int? jumlahWadah,
    bool? positif,
    String? namaKader,
    String? catatan,
    DateTime? tanggalPemeriksaan,
  }) {
    return Pemeriksaan(
      id: id ?? this.id,
      pemilik: pemilik ?? this.pemilik,
      alamat: alamat ?? this.alamat,
      jumlahWadah: jumlahWadah ?? this.jumlahWadah,
      positif: positif ?? this.positif,
      namaKader: namaKader ?? this.namaKader,
      catatan: catatan ?? this.catatan,
      tanggalPemeriksaan: tanggalPemeriksaan ?? this.tanggalPemeriksaan,
    );
  }
}