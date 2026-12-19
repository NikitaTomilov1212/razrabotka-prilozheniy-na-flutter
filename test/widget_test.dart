import 'support.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:my_app/main.dart';
import 'package:my_app/screens/main_screen.dart' show author;

void main() {
  testWidgets('Validation, navigation and roots', (t) async {
    testStore();
    await t.pumpWidget(Lab(store: WidgetStore()));
    await t.pumpAndSettle();
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text(author)),
      findsOneWidget,
    );
    Future<void> click(String text) async {
      final f = find.text(text);
      await t.ensureVisible(f);
      await t.pumpAndSettle();
      await t.tap(f);
      await t.pumpAndSettle();
    }

    Future<void> fill(List<String> v) async {
      for (int i = 0; i < 3; i++) {
        await t.enterText(find.byType(TextFormField).at(i), v[i]);
      }
      await click('Рассчитать');
    }

    await click('Рассчитать');
    expect(find.text('Введите число'), findsNWidgets(3));
    await fill(['0', 'bad', '1']);
    expect(find.text('a не может быть нулём'), findsOneWidget);
    await fill(['1', '-5', '6']);
    expect(find.text('Подтвердите согласие'), findsOneWidget);
    await click('Согласен на обработку данных');
    await click('Рассчитать');
    expect(find.text('x₁ = 2'), findsOneWidget);
    expect(find.text('x₂ = 3'), findsOneWidget);
    await click('Изменить коэффициенты');
    expect(find.text('-5'), findsOneWidget);
    await fill(['0,5', '1', '0.5']);
    expect(find.text('x = -1'), findsOneWidget);
    await click('Изменить коэффициенты');
    await fill(['1', '0', '1']);
    expect(find.text('Действительных корней нет'), findsOneWidget);
    await t.tap(find.byTooltip('История расчётов'));
    await t.pumpAndSettle();
    expect(find.text('История расчётов'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(3));
  });
}
