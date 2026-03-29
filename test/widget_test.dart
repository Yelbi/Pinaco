import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pinaco/app.dart';
import 'package:pinaco/core/database/app_database.dart';
import 'package:pinaco/core/providers/database_provider.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(AppDatabase()),
        ],
        child: const PinacoApp(),
      ),
    );
    expect(find.byType(PinacoApp), findsOneWidget);
  });
}
