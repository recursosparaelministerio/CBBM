import 'package:cbbm/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpResponsiveShell(
    WidgetTester tester, {
    required Size size,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      MaterialApp(
        home: MainPage(
          pages: const [
            Center(child: Text('Page 0')),
            Center(child: Text('Page 1')),
            Center(child: Text('Page 2')),
            Center(child: Text('Page 3')),
            Center(child: Text('Page 4')),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('uses drawer navigation on compact landscape screens', (
    WidgetTester tester,
  ) async {
    await pumpResponsiveShell(
      tester,
      size: const Size(800, 600),
    );

    expect(find.byTooltip('Open navigation menu'), findsOneWidget);
    expect(find.text('Page 0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows desktop navigation on wide screens', (
    WidgetTester tester,
  ) async {
    await pumpResponsiveShell(
      tester,
      size: const Size(1400, 900),
    );

    expect(find.byTooltip('Open navigation menu'), findsNothing);
    expect(find.text('Contacto'), findsOneWidget);

    await tester.tap(find.text('Contacto'));
    await tester.pumpAndSettle();

    expect(find.text('Page 4'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
