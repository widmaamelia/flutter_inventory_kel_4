class Product {
  final int? idProduk;
  final String namaProduk;
  final String? kategori;
  final String? merek;
  final double? harga;
  final String? spesifikasi;

  Product({
    this.idProduk,
    required this.namaProduk,
    this.kategori,
    this.merek,
    this.harga,
    this.spesifikasi,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      idProduk: json['id_produk'],
      namaProduk: json['nama_produk'],
      kategori: json['kategori'],
      merek: json['merek'],
      harga: json['harga'] != null
          ? double.tryParse(json['harga'].toString())
          : null,
      spesifikasi: json['spesifikasi'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama_produk': namaProduk,
      'kategori': kategori,
      'merek': merek,
      'harga': harga,
      'spesifikasi': spesifikasi,
    };
  }
}
