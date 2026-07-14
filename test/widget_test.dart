import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifelens/app.dart';

void main() {
  testWidgets('App renders timeline page', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: LifeLensApp(),
      ),
    );
    expect(find.text('Life Timeline'), findsOneWidget);
  });

  testWidgets('Bottom navigation is present', (WidgetTester tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: LifeLensApp(),
      ),
    );
    expect(find.text('Timeline'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Stories'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
