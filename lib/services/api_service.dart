import 'dart:convert';
import 'package:http/http.dart' as http;
import 'secure_storage.dart';

class ApiService {
  // Menggunakan IP 10.0.2.2 khusus agar Android Emulator bisa mengakses localhost laptopmu
  final String baseUrl = 'http://10.0.2.2:3000/api';
  final SecureStorage _secureStorage = SecureStorage();

  // ==========================================
  // [FEATURE F1] Fungsi Pembuatan Akun (Registrasi)
  // ==========================================
  Future<bool> register(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/register'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      // Jika berhasil dibuat (Created 201 atau OK 200)
      if (response.statusCode == 201 || response.statusCode == 200) {
        return true; 
      }
      return false;
    } catch (e) {
      print('Error registrasi: $e');
      return false;
    }
  }

  // ==========================================
  // [FEATURE F2] & [SECURITY S4] Fungsi Login & Terima JWT Token
  // ==========================================
  Future<bool> login(String email, String password) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/login'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // [SECURITY S2] Simpan token dengan aman ke Android Keystore
        await _secureStorage.saveToken(data['token']);
        return true;
      }
      return false;
    } catch (e) {
      print('Error login: $e');
      return false;
    }
  }

  // ==========================================
  // [FEATURE F5] & [SECURITY S4] Ambil Data menggunakan Token Authorization
  // ==========================================
  Future<List<dynamic>?> getDocuments() async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) return null; // Tolak jika tidak ada token (S4)

      final response = await http.get(
        Uri.parse('$baseUrl/documents'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error getDocuments: $e');
      return null;
    }
  }
}