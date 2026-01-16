import 'package:flutter_test/flutter_test.dart';
import 'package:app_bencana/main.dart';

void main() {
  testWidgets('Cek apakah judul aplikasi muncul', (WidgetTester tester) async {
    // Jalankan aplikasi
    await tester.pumpWidget(const MyApp());

    // Cari apakah teks 'Laporan Bencana Alam' ada di layar
    expect(find.text('Laporan Bencana Alam'), findsOneWidget);
  });
}