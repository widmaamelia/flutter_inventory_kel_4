class Inventory {
  final int? id;
  final int idProduk;
  final int jumlahStok;
  final int stokMinimum;
  final String? lokasiGudang;

  Inventory({
    this.id,
    required this.idProduk,
    required this.jumlahStok,
    required this.stokMinimum,
    this.lokasiGudang,
  });

  factory Inventory.fromJson(Map<String, dynamic> json) {
    return Inventory(
      id: json['id'],
      idProduk: json['id_produk'],
      jumlahStok: json['jumlah_stok'],
      stokMinimum: json['stok_minimum'],
      lokasiGudang: json['lokasi_gudang'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      "id_produk": idProduk,
      "jumlah_stok": jumlahStok,
      "stok_minimum": stokMinimum,
      "lokasi_gudang": lokasiGudang,
    };
  }
}
