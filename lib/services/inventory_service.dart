import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/inventory.dart';

class InventoryService {
  static const String baseUrl = "http://192.168.0.102:8002/inventory";

  // READ ALL
  static Future<List<Inventory>> getAllInventory() async {
    final res = await http.get(Uri.parse(baseUrl));
    if (res.statusCode == 200) {
      List data = jsonDecode(res.body);
      return data.map((e) => Inventory.fromJson(e)).toList();
    } else {
      throw Exception("Gagal memuat data inventory");
    }
  }

  // READ BY ID
  static Future<Inventory> getInventoryById(int id) async {
    final res = await http.get(Uri.parse("$baseUrl/$id"));
    if (res.statusCode == 200) {
      return Inventory.fromJson(jsonDecode(res.body));
    } else {
      throw Exception("Data tidak ditemukan");
    }
  }

  // CREATE
  static Future<Inventory> createInventory(Inventory inventory) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(inventory.toJson()),
    );
    if (res.statusCode == 200 || res.statusCode == 201) {
      final json = jsonDecode(res.body);
      return Inventory.fromJson(json['data']);
    } else {
      throw Exception("Gagal menambah inventory");
    }
  }

  // UPDATE
  static Future<Inventory> updateInventory(int id, Inventory inventory) async {
    final res = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(inventory.toJson()),
    );
    if (res.statusCode == 200) {
      final json = jsonDecode(res.body);
      return Inventory.fromJson(json['data']);
    } else {
      throw Exception("Gagal memperbarui inventory");
    }
  }

  // DELETE
  static Future<void> deleteInventory(int id) async {
    final res = await http.delete(Uri.parse("$baseUrl/$id"));
    if (res.statusCode != 200) {
      throw Exception("Gagal menghapus data");
    }
  }
}
