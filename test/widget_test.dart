import 'package:flutter_test/flutter_test.dart';
import 'package:my_app/main.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('Six local images', (tester) async {
    await tester.pumpWidget(const Gallery());
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Томилов Никита Павлович'),
      ),
      findsOneWidget,
    );
    expect(find.byType(Image), findsNWidgets(6));
    await tester.ensureVisible(find.text('06   Звёздная ночь'));
    expect(tester.takeException(), isNull);
  });
}
