import 'package:flutter_test/flutter_test.dart';
import 'package:seminar_kampus/main.dart';

void main() {
  testWidgets('Seminar App test', (WidgetTester tester) async {
    await tester.pumpWidget(const SeminarApp());
  });
}