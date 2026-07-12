import 'package:flutter/material.dart';
import '../services/secure_storage.dart';
import 'login_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  void _clearDataAndLogout(BuildContext context) async {
    await SecureStorage().deleteToken();
    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Keamanan'),
        backgroundColor: Colors.blue[900],
        foregroundColor: Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const ListTile(
            leading: Icon(Icons.shield, color: Colors.blue),
            title: Text('Status Keamanan: Aktif'),
            subtitle: Text('Proteksi Screenshot & Biometrik Berjalan'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            title: const Text('Hapus Data Lokal & Keluar', style: TextStyle(color: Colors.red)),
            subtitle: const Text('Menghapus token sesi dari Secure Storage'),
            onTap: () => _clearDataAndLogout(context),
          ),
        ],
      ),
    );
  }
}