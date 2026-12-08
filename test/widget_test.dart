import 'package:flutter_test/flutter_test.dart';
import 'package:successpro/main.dart';

void main() {
  testWidgets('Start screen shows the app name', (tester) async {
    await tester.pumpWidget(const SuccessProApp());
    expect(find.text('Success Pro', findRichText: true), findsOneWidget);
  });
}
