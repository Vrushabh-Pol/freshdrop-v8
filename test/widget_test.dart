import 'package:flutter_test/flutter_test.dart';
import 'package:freshdrop_app/main.dart';

void main() {
  testWidgets('FreshDropApp builds', (tester) async {
    await tester.pumpWidget(const FreshDropApp());
    expect(find.text('FreshDrop'), findsOneWidget);
  });
}
