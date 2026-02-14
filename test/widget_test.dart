import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:karate_rating_app/shared/app.dart';

void main() {
  testWidgets('Smoke test: app loads and shows title', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));

    expect(find.text('Karate Rating'), findsWidgets);
  });
}
