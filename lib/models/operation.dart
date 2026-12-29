abstract class Operation {
  final String title;
  final int amount;
  final String category;

  const Operation({
    required this.title,
    required this.amount,
    required this.category,
  });

  int signedAmount() {
    return isIncome() ? amount : -amount;
  }

  bool isIncome() {
    return category == 'Доход';
  }
}

class Income extends Operation {
  const Income({
    required super.title,
    required super.amount,
  }) : super(
          category: 'Доход',
        );
}

class Expense extends Operation {
  const Expense({
    required super.title,
    required super.amount,
    required super.category,
  });
}