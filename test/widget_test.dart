import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayaknya_bengkel/app.dart';

void main() {
  testWidgets('aplikasi dibuka ke layar login saat belum ada sesi',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: KayaknyaBengkelApp()));
    await tester.pumpAndSettle();

    expect(find.text('Selamat Datang!'), findsOneWidget);
  });
}