import 'package:flutter_test/flutter_test.dart';
import 'package:student_vault/main.dart';

void main() {
  testWidgets('App starts without crashing', (WidgetTester tester) async {
    // Membangun aplikasi kita menggunakan nama kelas yang benar
    await tester.pumpWidget(const StudentVaultApp());
  });
}