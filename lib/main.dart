import 'package:flutter/material.dart';
import 'screens/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'services/secure_storage.dart';

void main() {
  runApp(const StudentVaultApp());
}

class StudentVaultApp extends StatelessWidget {
  const StudentVaultApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Student Vault',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      // FutureBuilder untuk mengecek apakah user sudah memiliki token (sudah login)
      home: FutureBuilder<String?>(
        future: SecureStorage().getToken(),
        builder: (context, snapshot) {
          // Selama proses pengecekan token, tampilkan indikator loading
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          
          // [SECURITY S5] Access Control: 
          // Jika token ada, arahkan langsung ke Dashboard. Jika tidak, ke Login.
          if (snapshot.hasData && snapshot.data != null) {
            return const DashboardScreen();
          } else {
            return const LoginScreen();
          }
        },
      ),
    );
  }
}