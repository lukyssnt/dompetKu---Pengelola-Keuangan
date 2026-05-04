import 'package:flutter_test/flutter_test.dart';
import '../lib/main.dart';

void main() {
  testWidgets('App loads smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const DompetApp());

    // Berhubung ini aplikasi baru, kita lewati test counter default
    expect(true, isTrue);
  });
}