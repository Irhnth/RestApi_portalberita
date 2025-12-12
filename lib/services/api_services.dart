import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/news_models.dart'; 

class ApiService {
  final String baseUrl = "http://172.30.199.169:8000/api"; 

  Future<String?> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        body: {
          'email': email, 
          'password': password
        },
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['token'];
        
        // Simpan token ke memori HP
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        
        return null; // Return null artinya sukses tanpa error
      } else {
        // Jika login gagal (misal password salah)
        return "Login Gagal: Periksa Email/Password Anda";
      }
    } catch (e) {
      return "Terjadi kesalahan koneksi: $e";
    }
  }

  // 2. GET NEWS: Mengambil daftar berita
  Future<List<News>> getNews() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/news'));
      
      if (response.statusCode == 200) {
        List jsonResponse = json.decode(response.body);
        return jsonResponse.map((data) => News.fromJson(data)).toList();
      } else {
        throw Exception('Gagal memuat berita dari server');
      }
    } catch (e) {
      throw Exception('Error koneksi: $e');
    }
  }

  // 3. GET NEWS DETAIL: Ambil detail 1 berita (untuk refresh komentar)
  Future<News> getNewsDetail(int id) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/news/$id'));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return News.fromJson(data);
      } else {
        throw Exception('Gagal memuat detail berita');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  // 4. POST COMMENT: Mengirim komentar (Butuh Token)
  Future<bool> postComment(int newsId, String body) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('token');

      if (token == null) return false; // User belum login

      final response = await http.post(
        Uri.parse('$baseUrl/news/$newsId/comment'),
        headers: {
          'Authorization': 'Bearer $token', // Wajib kirim token
          'Accept': 'application/json',
        },
        body: {'body': body},
      );

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (e) {
      print("Error posting comment: $e");
      return false;
    }
  }

  // 5. CEK STATUS LOGIN: Apakah token tersimpan?
  Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey('token');
  }

  // 6. LOGOUT: Hapus token dari HP & Server
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('token');

    // (Opsional) Request ke backend untuk menghanguskan token di database
    if (token != null) {
      try {
        await http.post(
          Uri.parse('$baseUrl/logout'),
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        );
      } catch (e) {
        print("Logout API error: $e"); // Tetap lanjut logout lokal meski server error
      }
    }

    // Hapus token dari penyimpanan lokal HP
    await prefs.remove('token');
  }

  // 7. REGISTER: Mendaftar akun baru
  Future<String?> register(String name, String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        body: {
          'name': name,
          'email': email,
          'password': password,
        },
        headers: {'Accept': 'application/json'},
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final data = json.decode(response.body);
        final token = data['token']; // Backend Laravel kita mengembalikan token saat register
        
        // Simpan token agar user langsung login setelah daftar
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('token', token);
        
        return null; // Null artinya sukses
      } else {
        // Parsing pesan error dari Laravel (misal: Email sudah ada)
        final errorData = json.decode(response.body);
        return errorData['message'] ?? "Registrasi Gagal";
      }
    } catch (e) {
      return "Terjadi kesalahan koneksi: $e";
    }
  }
}