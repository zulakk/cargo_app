import 'package:cargo_app/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('хоосон форм алдаа харуулна', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthScreen()));
    await tester.tap(find.widgetWithText(FilledButton, 'Нэвтрэх'));
    await tester.pump();
    expect(find.text('Утас 8 оронтой, 6–9-өөр эхэлнэ'), findsOneWidget);
    expect(find.text('Нууц үг 6-аас доошгүй тэмдэгт'), findsOneWidget);
  });
}
