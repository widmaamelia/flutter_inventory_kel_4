import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ProductService {
  static const String baseUrl = "http://192.168.0.102:3001/products";

  // READ ALL
  static Future<List<Product>> getAllProducts() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Gagal memuat data produk");
    }
  }

  // READ BY ID
  static Future<Product> getProductById(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/$id"));
    if (res.statusCode == 200) {
      return Product.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Produk tidak ditemukan");
    }
  }

  // CREATE
  static Future<Product> createProduct(Product product) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (res.statusCode == 201) {
      return Product.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Gagal menambah produk: ${res.body}");
    }
  }

  // UPDATE
  static Future<Product> updateProduct(int id, Product product) async {
    final res = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(product.toJson()),
    );
    if (res.statusCode == 200) {
      return Product.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Gagal memperbarui produk: ${res.body}");
    }
  }

  // DELETE
  static Future<void> deleteProduct(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/$id"));
    if (res.statusCode != 200) {
      throw Exception("Gagal menghapus produk");
    }
  }
}
