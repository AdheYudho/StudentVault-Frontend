import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorage {
  // [SECURITY S2 & S3] Menggunakan flutter_secure_storage (Enkripsi KeyStore)
  // DILARANG menggunakan SharedPreferences biasa untuk menyimpan token.
  final _storage = const FlutterSecureStorage();

  // Menyimpan token ke penyimpanan terenkripsi
  Future<void> saveToken(String token) async {
    await _storage.write(key: 'jwt_token', value: token);
  }

  // Mengambil token
  Future<String?> getToken() async {
    return await _storage.read(key: 'jwt_token');
  }

  // Menghapus token (Dipakai saat Logout)
  Future<void> deleteToken() async {
    await _storage.delete(key: 'jwt_token');
  }
}