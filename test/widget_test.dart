import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:qaws_aggregator/app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('app launches into the splash screen', (tester) async {
    await tester.pumpWidget(const QawsApp());
    await tester.pump();
    expect(find.text('QAWS Aggregators'), findsWidgets);
    expect(find.text('Aggregator Reconciliation'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
  });
}
