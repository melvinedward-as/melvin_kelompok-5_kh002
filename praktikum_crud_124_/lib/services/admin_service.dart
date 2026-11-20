import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/admin.dart';

class AdminService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  // Mengambil seluruh data Admin
  Future<List<Admin>> getAdmins() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => Admin.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil daftar Admin');
    }
  }

  // Mengambil satu data Admin berdasarkan ID
  Future<Admin> getAdmin(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return Admin.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Admin dengan ID $id tidak ditemukan');
    }
  }

  // Menghapus data Admin berdasarkan ID
  Future<bool> deleteAdmin(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    return response.statusCode == 200;
  }
}