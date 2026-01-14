class Distribution {
  final String? id;
  final int idProduk;
  final int jumlahKirim;
  final String tujuan;
  final String statusPengiriman;
  final DateTime? tanggalKirim;

  Distribution({
    this.id,
    required this.idProduk,
    required this.jumlahKirim,
    required this.tujuan,
    required this.statusPengiriman,
    this.tanggalKirim,
  });

  // =========================
  // FROM JSON (API → APP)
  // =========================
  factory Distribution.fromJson(Map<String, dynamic> json) {
    return Distribution(
      id: json['id'], // ✅ BACKEND PAKE id
      idProduk: json['idProduk'] is int
          ? json['idProduk']
          : int.parse(json['idProduk'].toString()),
      jumlahKirim: json['jumlahKirim'] is int
          ? json['jumlahKirim']
          : int.parse(json['jumlahKirim'].toString()),
      tujuan: json['tujuan'] ?? '',
      statusPengiriman: json['statusPengiriman'] ?? '',
      tanggalKirim: json['tanggalKirim'] != null
          ? DateTime.parse(json['tanggalKirim'])
          : null,
    );
  }

  // =========================
  // TO JSON (APP → API)
  // =========================
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id, // ✅ PENTING: BUKAN _id
      'idProduk': idProduk,
      'jumlahKirim': jumlahKirim,
      'tujuan': tujuan,
      'statusPengiriman': statusPengiriman,
    };
  }

  // =========================
  // COPY WITH (BUAT UPDATE STATUS KURIR)
  // =========================
  Distribution copyWith({
    String? id,
    int? idProduk,
    int? jumlahKirim,
    String? tujuan,
    String? statusPengiriman,
    DateTime? tanggalKirim,
  }) {
    return Distribution(
      id: id ?? this.id,
      idProduk: idProduk ?? this.idProduk,
      jumlahKirim: jumlahKirim ?? this.jumlahKirim,
      tujuan: tujuan ?? this.tujuan,
      statusPengiriman: statusPengiriman ?? this.statusPengiriman,
      tanggalKirim: tanggalKirim ?? this.tanggalKirim,
    );
  }
}
