import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:unit_converter/main.dart';

void main() {
  testWidgets('перераховує метри в кілометри', (tester) async {
    await tester.pumpWidget(const ConverterApp());

    await tester.enterText(find.byType(TextField), '1500');
    await tester.tap(find.text('Перерахувати'));
    await tester.pump();

    expect(find.byKey(const Key('result')), findsOneWidget);
    expect(find.text('1.5 кілометри'), findsOneWidget);
  });

  testWidgets('текст замість числа дає повідомлення, а не помилку',
      (tester) async {
    await tester.pumpWidget(const ConverterApp());

    await tester.enterText(find.byType(TextField), 'abc');
    await tester.tap(find.text('Перерахувати'));
    await tester.pump();

    expect(find.textContaining('не число'), findsOneWidget);
    expect(find.byKey(const Key('result')), findsNothing);
  });
}
