import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/distribution.dart';

class DistributionService {
  static const String baseUrl = "http://192.168.0.102:8083/distributions";

  // =========================
  // GET ALL
  // =========================
  static Future<List<Distribution>> getAllDistributions() async {
    final res = await http.get(Uri.parse(baseUrl));

    print("📦 [GET ALL] status: ${res.statusCode}");
    print("📦 [GET ALL] body: ${res.body}");

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      if (body is List) {
        return body.map((e) => Distribution.fromJson(e)).toList();
      } else if (body is Map && body.containsKey('data')) {
        return (body['data'] as List)
            .map((e) => Distribution.fromJson(e))
            .toList();
      } else {
        throw Exception("Format data tidak valid: ${res.body}");
      }
    } else {
      throw Exception("Gagal memuat data (${res.statusCode})");
    }
  }

  // =========================
  // GET BY ID
  // =========================
  static Future<Distribution> getDistributionById(String id) async {
    final res = await http.get(Uri.parse("$baseUrl/$id"));

    print("📦 [GET BY ID] status: ${res.statusCode}");
    print("📦 [GET BY ID] body: ${res.body}");

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final jsonData = body is Map<String, dynamic> && body.containsKey('data')
          ? body['data']
          : body;
      return Distribution.fromJson(jsonData);
    } else {
      throw Exception("Data tidak ditemukan (${res.statusCode})");
    }
  }

  // =========================
  // CREATE (ADMIN)
  // =========================
  static Future<Distribution> createDistribution(Distribution d) async {
    final res = await http.post(
      Uri.parse(baseUrl),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(d.toJson()),
    );

    print("📦 [CREATE] status: ${res.statusCode}");
    print("📦 [CREATE] body: ${res.body}");

    if (res.statusCode == 201 || res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final jsonData = body is Map<String, dynamic> && body.containsKey('data')
          ? body['data']
          : body;
      return Distribution.fromJson(jsonData);
    } else if (res.statusCode == 400) {
      final err = jsonDecode(res.body);
      throw Exception(err['error'] ?? "Validasi gagal");
    } else {
      throw Exception("Gagal menambah data: ${res.body}");
    }
  }

  // =========================
  // UPDATE FULL (ADMIN)
  // =========================
  static Future<Distribution> updateDistribution(
      String id, Distribution d) async {
    final res = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(d.toJson()),
    );

    print("📦 [UPDATE] status: ${res.statusCode}");
    print("📦 [UPDATE] body: ${res.body}");

    if (res.statusCode == 200) {
      final body = jsonDecode(res.body);
      final jsonData = body is Map<String, dynamic> && body.containsKey('data')
          ? body['data']
          : body;
      return Distribution.fromJson(jsonData);
    } else if (res.statusCode == 400) {
      final err = jsonDecode(res.body);
      throw Exception(err['error'] ?? "Data tidak valid");
    } else {
      throw Exception("Gagal memperbarui data: ${res.body}");
    }
  }

  // =========================
  // UPDATE STATUS (KURIR)
  // =========================
  static Future<void> updateStatus(
      String id, Distribution d, String status) async {
    final updated = Distribution(
      id: d.id,
      idProduk: d.idProduk,
      jumlahKirim: d.jumlahKirim,
      tujuan: d.tujuan,
      tanggalKirim: d.tanggalKirim,
      statusPengiriman: status,
    );

    final res = await http.put(
      Uri.parse("$baseUrl/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode(updated.toJson()),
    );

    print("📦 [UPDATE STATUS] status: ${res.statusCode}");
    print("📦 [UPDATE STATUS] body: ${res.body}");

    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['error'] ?? "Gagal mengubah status");
    }
  }

  // =========================
  // DELETE (ADMIN)
  // =========================
  static Future<void> deleteDistribution(String id) async {
    final res = await http.delete(Uri.parse("$baseUrl/$id"));

    print("📦 [DELETE] status: ${res.statusCode}");
    print("📦 [DELETE] body: ${res.body}");

    if (res.statusCode != 200) {
      final err = jsonDecode(res.body);
      throw Exception(err['error'] ?? "Gagal menghapus data");
    }
  }
}
