import 'package:flutter/material.dart';

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Informasi Privasi'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: const Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Kebijakan Privasi & Keamanan', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            Text('1. Penyimpanan Data Lokal:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Aplikasi ini menggunakan penyimpanan terenkripsi (Android Keystore) untuk menyimpan Token Sesi secara lokal. Data ini tidak bisa dibaca oleh aplikasi lain.'),
            SizedBox(height: 12),
            Text('2. Izin Biometrik:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Izin sidik jari (Biometrik) digunakan secara eksklusif di dalam perangkat untuk memvalidasi identitas pengguna sebelum menampilkan data sensitif. Data sidik jari tidak pernah dikirim ke server.'),
            SizedBox(height: 12),
            Text('3. Data Dummy:', style: TextStyle(fontWeight: FontWeight.bold)),
            Text('Sesuai ketentuan, seluruh dokumen dan akun yang diproses dalam aplikasi ini adalah data simulasi (dummy).'),
          ],
        ),
      ),
    );
  }
}