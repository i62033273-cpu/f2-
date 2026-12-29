import 'package:flutter_application_3/logic/wallet.dart';
import 'package:flutter_application_3/models/operation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('tracks income, expenses, and integer category totals', () {
    final wallet = Wallet()
      ..add(const Income(title: 'Зарплата', amount: 1000))
      ..add(const Expense(title: 'Продукты', amount: 500, category: 'Еда'))
      ..add(const Expense(title: 'Автобус', amount: 200, category: 'Транспорт'));

    expect(wallet.balance(), 300);
    expect(wallet.totalIncome(), 1000);
    expect(wallet.totalExpense(), 700);
    expect(wallet.expensesByCategory(), {'Еда': 500, 'Транспорт': 200});
  });

  test('allows the balance to become negative after overspending', () {
    final wallet = Wallet()
      ..add(const Expense(title: 'Покупка', amount: 750, category: 'Другое'));

    expect(wallet.balance(), -750);
  });
}
