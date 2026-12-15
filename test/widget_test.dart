// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:first_app/main.dart';
import 'package:first_app/screens/home_page.dart';
import 'package:first_app/screens/login_page.dart';

void main() {
  testWidgets('shows the designed login page', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MyApp());

    final panelRect = tester.getRect(find.byKey(const Key('login-panel')));
    expect(panelRect.top, closeTo(289, 1));
    expect(panelRect.bottom, closeTo(471, 1));
    for (final field in find.byType(TextField).evaluate()) {
      expect(
        panelRect.contains(tester.getRect(find.byWidget(field.widget)).center),
        isTrue,
      );
    }

    expect(find.text('Welcome to MY APP!!!'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.widgetWithText(ElevatedButton, 'Login'), findsOneWidget);
    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isTrue);
    expect(checkbox.fillColor!.resolve({WidgetState.selected}), Colors.white);
    expect(checkbox.checkColor, const Color(0xFF9E9E9E));

    await tester.tap(find.byIcon(Icons.visibility_off_outlined));
    await tester.pump();

    expect(find.byIcon(Icons.visibility_outlined), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).last).obscureText,
      isFalse,
    );
  });

  testWidgets('sends credentials to the authenticator and opens HomePage', (
    WidgetTester tester,
  ) async {
    final receivedCredentials = <String>[];
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(
          authenticate: (username, password) async {
            receivedCredentials
              ..add(username)
              ..add(password);
            return {
              'id': 1,
              'username': username,
              'fullname': 'Somchai Jaidee',
            };
          },
        ),
      ),
    );

    await tester.enterText(find.byType(TextField).first, '  student  ');
    await tester.enterText(find.byType(TextField).last, '1234');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pumpAndSettle();

    expect(receivedCredentials, ['student', '1234']);
    expect(find.byType(HomePage), findsOneWidget);
    expect(find.text('ยินดีต้อนรับ'), findsOneWidget);
    expect(find.text('Somchai Jaidee'), findsOneWidget);
  });

  testWidgets('shows an error when the authenticator rejects credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: LoginPage(authenticate: (username, password) async => null),
      ),
    );

    await tester.enterText(find.byType(TextField).first, 'student');
    await tester.enterText(find.byType(TextField).last, 'wrong');
    await tester.tap(find.widgetWithText(ElevatedButton, 'Login'));
    await tester.pump();

    expect(find.text('Username หรือ Password ไม่ถูกต้อง'), findsOneWidget);
    expect(find.byType(HomePage), findsNothing);
  });
}
