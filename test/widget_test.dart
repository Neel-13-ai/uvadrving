import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uva_admin_app/app.dart';

void main() {
  testWidgets('App smoke test initializes properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: UvaAdminApp(),
      ),
    );

    expect(find.byType(UvaAdminApp), findsOneWidget);
  });
}
