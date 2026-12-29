import 'package:flutter_application_3/screens/wallet_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _pumpWallet(WidgetTester tester) async {
  tester.view.physicalSize = const Size(768, 1280);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  await tester.pumpWidget(const MaterialApp(home: WalletScreen()));
  await tester.pumpAndSettle();
}

Future<void> _enterOperation(
  WidgetTester tester, {
  required String title,
  required String amount,
}) async {
  final fields = find.byType(TextField);
  await tester.enterText(fields.at(0), title);
  await tester.enterText(fields.at(1), amount);
}

Future<void> _submitOperation(WidgetTester tester) async {
  await tester.ensureVisible(find.text('Добавить'));
  await tester.tap(find.text('Добавить'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('rejects empty names, non-numeric and negative amounts', (
    tester,
  ) async {
    await _pumpWallet(tester);

    await _submitOperation(tester);
    expect(find.text('Введите название и сумму больше нуля'), findsOneWidget);

    await _enterOperation(tester, title: 'Покупка', amount: 'abc');
    await _submitOperation(tester);
    expect(find.text('Введите название и сумму больше нуля'), findsOneWidget);

    await _enterOperation(tester, title: 'Покупка', amount: '-5');
    await _submitOperation(tester);
    expect(find.text('Введите название и сумму больше нуля'), findsOneWidget);
    expect(find.text('Операций пока нет'), findsOneWidget);
  });

  testWidgets('income adds to balance and hides expense categories', (
    tester,
  ) async {
    await _pumpWallet(tester);
    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(find.text('Еда'), findsNothing);
    await _enterOperation(tester, title: 'Зарплата', amount: '1000');
    await _submitOperation(tester);

    expect(find.text('1000 сом'), findsNWidgets(2));
    expect(find.text('+1000 сом'), findsOneWidget);
    expect(find.text('Еда'), findsNothing);
  });

  testWidgets('expense shows its category, icon, statistics, and red amount', (
    tester,
  ) async {
    await _pumpWallet(tester);
    await _enterOperation(tester, title: 'Продукты', amount: '500');
    await _submitOperation(tester);

    expect(find.text('Еда'), findsWidgets);
    expect(find.byIcon(Icons.restaurant), findsWidgets);
    expect(find.text('Расходы по категориям'), findsOneWidget);
    expect(find.text('−500 сом'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('−500 сом')).style?.color,
      const Color(0xFFE53935),
    );
  });

  testWidgets(
    'filters income, deletes the last operation, and resets balance',
    (tester) async {
      await _pumpWallet(tester);
      await _enterOperation(tester, title: 'Обед', amount: '500');
      await _submitOperation(tester);

      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      await _enterOperation(tester, title: 'Зарплата', amount: '1000');
      await _submitOperation(tester);

      await tester.tap(find.text('Доходы').first);
      await tester.pumpAndSettle();
      expect(find.text('Зарплата'), findsOneWidget);
      expect(find.text('Обед'), findsNothing);

      await tester.tap(find.text('Все').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Удалить операцию').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Удалить операцию').first);
      await tester.pumpAndSettle();

      expect(find.text('Операций пока нет'), findsOneWidget);
      expect(find.text('0 сом'), findsWidgets);
    },
  );

  testWidgets('shows an alert color when expenses exceed income', (
    tester,
  ) async {
    await _pumpWallet(tester);
    await _enterOperation(tester, title: 'Покупка', amount: '500');
    await _submitOperation(tester);

    expect(
      tester.widget<Text>(find.text('-500 сом')).style?.color,
      Colors.orangeAccent,
    );
  });
}
