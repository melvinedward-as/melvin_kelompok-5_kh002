import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ApiService {
  static const String baseUrl = 'https://jsonplaceholder.typicode.com/users';

  // GET: Mengambil seluruh data User
  Future<List<User>> getUsers() async {
    final response = await http.get(Uri.parse(baseUrl));
    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((json) => User.fromJson(json)).toList();
    } else {
      throw Exception('Gagal mengambil daftar User');
    }
  }

  // GET: Mengambil satu data User berdasarkan ID
  Future<User> getUser(int id) async {
    final response = await http.get(Uri.parse('$baseUrl/$id'));
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('User dengan ID $id tidak ditemukan');
    }
  }

  // POST: Menambahkan User baru berdasarkan ID dari NIM (1641)
  Future<User> createUser(User user) async {
    final response = await http.post(
      Uri.parse(baseUrl),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(user.toJson()),
    );
    if (response.statusCode == 201) {
      final data = jsonDecode(response.body);
      // JSONPlaceholder selalu mengembalikan id: 11, kita pertahankan ID NIM
      return User(
        id: user.id,
        name: data['name'] ?? user.name,
        email: data['email'] ?? user.email,
        city: data['city'] ?? user.city,
      );
    } else {
      throw Exception('Gagal menambahkan User');
    }
  }

  // PUT: Memperbarui nama dan email User
  Future<User> updateUserPut(int id, String name, String email, String city) async {
    final response = await http.put(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'id': id,
        'name': name,
        'email': email,
        'city': city,
      }),
    );
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal memperbarui User (PUT)');
    }
  }

  // PATCH: Menambahkan teks "- Flutter Developer" pada nama User
  Future<User> updateUserPatch(int id, String currentName) async {
    final updatedName = '$currentName - Flutter Developer';
    final response = await http.patch(
      Uri.parse('$baseUrl/$id'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'name': updatedName}),
    );
    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Gagal memperbarui User (PATCH)');
    }
  }

  // DELETE: Menghapus User berdasarkan ID
  Future<bool> deleteUser(int id) async {
    final response = await http.delete(Uri.parse('$baseUrl/$id'));
    return response.statusCode == 200;
  }
}