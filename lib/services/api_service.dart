import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  // GANTI IP sesuai komputer kamu:
  // - Emulator Android Studio: http://10.0.2.2:8001
  // - HP di jaringan yang sama: http://192.168.x.x:8001
  static const String baseUrl = "http://192.168.0.102:8001";

  // ============================
  // LOGIN  -> POST /login
  // ============================
  static Future<User> login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'email': email,
        'password': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromJson(data);
    } else {
      final error = json.decode(response.body)['error'] ?? 'Login gagal';
      throw Exception(error);
    }
  }

  // ============================
  // REGISTER -> POST /users
  // ============================
  static Future<User> register(User user) async {
    final response = await http.post(
      Uri.parse('$baseUrl/users'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(user.toJson()),
    );

    if (response.statusCode == 201) {
      final data = json.decode(response.body);
      return User.fromJson(data);
    } else {
      final error = json.decode(response.body)['error'] ?? 'Registrasi gagal';
      throw Exception(error);
    }
  }

  // ============================
  // GET ALL USERS -> GET /users
  // ============================
  static Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse('$baseUrl/users'));
    if (response.statusCode == 200) {
      final List list = json.decode(response.body);
      return list.map((e) => User.fromJson(e)).toList();
    } else {
      throw Exception('Gagal memuat data user');
    }
  }

  // ============================
  // GET USER BY ID -> GET /users/{id}
  // ============================
  static Future<User> getUserById(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/users/$id'));
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromJson(data);
    } else {
      final error = json.decode(response.body)['error'] ?? 'Gagal mengambil user';
      throw Exception(error);
    }
  }

  // ============================
  // UPDATE USER -> PUT /users/{id}
  // ============================
  static Future<User> updateUser(int id, User user) async {
    final response = await http.put(
      Uri.parse('$baseUrl/users/$id'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode(user.toJson()),
    );

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      return User.fromJson(data);
    } else {
      final error = json.decode(response.body)['error'] ?? 'Update gagal';
      throw Exception(error);
    }
  }

  // ============================
  // DELETE USER -> DELETE /users/{id}
  // ============================
  static Future<void> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/users/$id'));
    if (response.statusCode != 200) {
      final error = json.decode(response.body)['error'] ?? 'Gagal menghapus user';
      throw Exception(error);
    }
  }
}
