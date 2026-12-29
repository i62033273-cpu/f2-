import '../models/operation.dart';

class Wallet {
  final List<Operation> operations = [];

  void add(Operation operation) {
    operations.insert(0, operation);
  }

  void remove(Operation operation) {
    operations.remove(operation);
  }

  double balance() {
    return operations.fold(
      0.0,
      (total, operation) => total + operation.signedAmount().toDouble(),
    );
  }

  double totalIncome() {
    return operations
        .where((operation) => operation.isIncome())
        .fold(0.0, (total, operation) => total + operation.amount);
  }

  double totalExpense() {
    return operations
        .where((operation) => !operation.isIncome())
        .fold(0.0, (total, operation) => total + operation.amount);
  }

  Map<String, int> expensesByCategory() {
    final result = <String, int>{};

    for (final operation in operations) {
      if (!operation.isIncome()) {
        result.update(
          operation.category,
          (total) => total + operation.amount,
          ifAbsent: () => operation.amount,
        );
      }
    }

    return result;
  }
}
