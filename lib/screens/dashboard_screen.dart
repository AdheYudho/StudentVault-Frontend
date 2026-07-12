import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:http/http.dart' as http;
import '../services/secure_storage.dart';
import 'login_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({Key? key}) : super(key: key);

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final LocalAuthentication _auth = LocalAuthentication();
  final SecureStorage _secureStorage = SecureStorage();
  
  bool _isAuthenticated = false;
  bool _isLoading = false;
  List<dynamic> _documents = [];

  @override
  void initState() {
    super.initState();
    // Memanggil validasi sidik jari segera setelah layar dibuka
    _checkBiometricAndFetchData();
  }

  // [SECURITY P1] Biometric Authentication dengan logika FAIL-SECURE
  Future<void> _checkBiometricAndFetchData() async {
    try {
      // Menggunakan penulisan local_auth versi lama tanpa stickyAuth
      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Pindai sidik jari Anda untuk melihat dokumen rahasia',
        biometricOnly: true, 
      );

      if (didAuthenticate) {
        // Jika Sidik Jari Benar
        setState(() {
          _isAuthenticated = true;
        });
        _fetchData(); // Lanjut tarik data dari API
      } else {
        // Jika dibatalkan (Cancel) atau Sidik Jari Salah
        debugPrint('[SECURITY] Autentikasi dibatalkan oleh pengguna.');
        _logout(); // Tendang kembali ke halaman Login
      }
    } catch (e) {
      // Jika terjadi error pada sensor (misal tidak ada sensor di perangkat atau ditekan cancel)
      debugPrint('[ERROR] Sistem Biometrik bermasalah: $e');
      _logout(); // Tetap tendang ke halaman Login (Fail-Secure)
    }
  }

  // [SECURITY S4] Secure API Fetching (Menggunakan JWT Token)
  Future<void> _fetchData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Mengambil token dari Android Keystore
      String? token = await _secureStorage.getToken();

      if (token == null) {
        _logout();
        return;
      }

      // Endpoint API Backend Node.js lokal
      final response = await http.get(
        Uri.parse('http://10.0.2.2:3000/api/documents'),
        headers: {
          'Authorization': 'Bearer $token', // Memasukkan token ke Header
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _documents = jsonDecode(response.body);
          _isLoading = false;
        });
      } else {
        // Jika token kedaluwarsa atau server menolak akses (401/403)
        debugPrint('[SECURITY] Akses API ditolak: ${response.statusCode}');
        _logout();
      }
    } catch (e) {
      debugPrint('[ERROR] Gagal terhubung ke API: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  // [SECURITY S5] Fungsi Logout (Menghapus Token Permanen)
  void _logout() async {
    await _secureStorage.deleteToken(); // Kunci dihancurkan dari hardware
    if (!mounted) return;
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dokumen Rahasia', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      // [FITUR F6 & F7] Drawer Pengaturan
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1A237E)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.shield, color: Colors.white, size: 50),
                  SizedBox(height: 10),
                  Text(
                    'Student Vault',
                    style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.privacy_tip_outlined),
              title: const Text('Kebijakan Privasi'),
              onTap: () {
                // Tampilkan info privasi (F7)
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Informasi Privasi', style: TextStyle(fontWeight: FontWeight.bold)),
                    content: const Text('Aplikasi ini menggunakan enkripsi perangkat keras dan autentikasi biometrik. Data Anda tersimpan aman dan tidak diekspos ke pihak ketiga.'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('TUTUP'),
                      )
                    ],
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.delete_forever, color: Colors.red),
              title: const Text(
                'Hapus Data Lokal & Keluar',
                style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
              ),
              onTap: _logout, // Memanggil fungsi logout yang aman
            ),
          ],
        ),
      ),
      // Layar Utama (Menahan tampilan sampai biometrik valid)
      body: !_isAuthenticated
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.fingerprint, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('Menunggu Autentikasi Biometrik...', style: TextStyle(fontSize: 16)),
                ],
              ),
            )
          : _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _fetchData,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0),
                    itemCount: _documents.length,
                    itemBuilder: (context, index) {
                      final doc = _documents[index];
                      return Card(
                        elevation: 3,
                        margin: const EdgeInsets.only(bottom: 12.0),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          // Ikon Perisai Keamanan Hijau
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.greenAccent.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.verified_user_outlined, color: Colors.green),
                          ),
                          title: Text(
                            doc['title'] ?? 'Dokumen Rahasia',
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              'Nilai: ${doc['grade'] ?? '-'}  •  ${doc['status'] ?? 'Terverifikasi'}',
                              style: TextStyle(color: Colors.grey[700]),
                            ),
                          ),
                          trailing: const Icon(Icons.download_rounded, color: Colors.indigo),
                          onTap: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text('Dokumen dienkripsi, tidak dapat diunduh.'),
                                backgroundColor: Colors.blue[900],
                                behavior: SnackBarBehavior.floating,
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}