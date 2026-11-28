import 'package:calculadora/screens/calculator_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Shows the calculator keypad', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(400, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const MaterialApp(home: MyWidget()));

    expect(find.byType(ElevatedButton), findsNWidgets(20));
    expect(find.widgetWithText(ElevatedButton, 'AC'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, '0'), findsOneWidget);
    expect(find.widgetWithText(ElevatedButton, '='), findsOneWidget);
    expect(
      find.widgetWithIcon(ElevatedButton, Icons.backspace_rounded),
      findsOneWidget,
    );

    final doubleZero = find.widgetWithText(ElevatedButton, '00');
    await tester.tap(doubleZero);
    await tester.tap(find.widgetWithText(ElevatedButton, '7'));
    await tester.tap(doubleZero);
    await tester.pump();

    expect(find.text('700'), findsOneWidget);
  });
}
