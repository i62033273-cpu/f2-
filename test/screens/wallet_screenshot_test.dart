import 'package:flutter_application_3/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('captures the README app screenshot', (tester) async {
    tester.view.physicalSize = const Size(768, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      const RepaintBoundary(key: Key('app-screenshot'), child: MyApp()),
    );
    await tester.pumpAndSettle();

    await expectLater(
      find.byKey(const Key('app-screenshot')),
      matchesGoldenFile('../../screenshots/wallet.png'),
    );
  });
}
