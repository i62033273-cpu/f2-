import 'package:material_ui/material_ui.dart';

import '../data/categories.dart';
import '../logic/wallet.dart';
import '../models/operation.dart';
import '../theme/app_colors.dart';
import '../widgets/balance_card.dart';
import '../widgets/expense_category_stats.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final Wallet wallet = Wallet();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();

  bool isIncome = false;
  String selectedCategory = expenseCategories.first;
  String _historyFilter = 'Все';

  List<Operation> get _visibleOperations {
    if (_historyFilter == 'Доходы') {
      return wallet.operations
          .where((operation) => operation.isIncome())
          .toList();
    }
    if (_historyFilter == 'Расходы') {
      return wallet.operations
          .where((operation) => !operation.isIncome())
          .toList();
    }
    return wallet.operations;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  void addOperation() {
    final name = _nameController.text.trim();
    final amount = int.tryParse(_amountController.text.trim());

    if (name.isEmpty || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Введите название и сумму больше нуля')),
      );
      return;
    }

    final operation = isIncome
        ? Income(title: name, amount: amount)
        : Expense(title: name, amount: amount, category: selectedCategory);

    setState(() {
      wallet.add(operation);
      _nameController.clear();
      _amountController.clear();
      _historyFilter = 'Все';
    });
  }

  void _showSettings() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF32234A),
        title: const Text('Настройки', style: TextStyle(color: Colors.white)),
        content: const Text(
          'Валюта приложения — сом.',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF170D2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF170D2A),
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          'Мой кошелёк',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Настройки',
            onPressed: _showSettings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: Stack(
        children: [
          const Positioned.fill(
            child: CustomPaint(painter: _WalletBackgroundPainter()),
          ),
          SafeArea(
            top: false,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final horizontalPadding = constraints.maxWidth > 760
                    ? 28.0
                    : 16.0;
                final visibleOperations = _visibleOperations;

                return ListView(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    14,
                    horizontalPadding,
                    28,
                  ),
                  children: [
                    BalanceCard(
                      balance: wallet.balance(),
                      income: wallet.totalIncome(),
                      expense: wallet.totalExpense(),
                    ),
                    if (wallet.expensesByCategory().isNotEmpty) ...[
                      const SizedBox(height: 18),
                      ExpenseCategoryStats(
                        expenses: wallet.expensesByCategory(),
                      ),
                    ],
                    const SizedBox(height: 20),
                    _buildForm(),
                    const SizedBox(height: 24),
                    const Text(
                      'История операций',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildHistoryFilters(),
                    const SizedBox(height: 10),
                    if (visibleOperations.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withValues(alpha: 0.16),
                          ),
                        ),
                        child: const Text(
                          'Операций пока нет',
                          style: TextStyle(color: Colors.white70),
                        ),
                      )
                    else
                      ...visibleOperations.map(_buildOperationTile),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryFilters() {
    const filters = ['Все', 'Доходы', 'Расходы'];

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: filters.map(_buildHistoryFilterChip).toList(),
    );
  }

  Widget _buildHistoryFilterChip(String filter) {
    final selected = _historyFilter == filter;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () {
          setState(() {
            _historyFilter = filter;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF8545E8)
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Colors.white.withValues(alpha: selected ? 0.08 : 0.16),
            ),
          ),
          child: Text(
            filter,
            style: TextStyle(
              color: Colors.white,
              fontWeight: selected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOperationTile(Operation operation) {
    final income = operation.isIncome();

    return Card(
      color: const Color(0xFFF4EFFA),
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 5),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: AppColors.primary,
          child: Icon(
            categoryIcons[operation.category] ?? Icons.category,
            color: Colors.white,
          ),
        ),
        title: Text(
          operation.title,
          style: const TextStyle(
            color: Color(0xFF231A33),
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          operation.category,
          style: const TextStyle(color: Color(0xFF655B70)),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${income ? '+' : '−'}${_formatAmount(operation.amount.toDouble())} сом',
              style: TextStyle(
                color: income ? const Color(0xFF25834E) : AppColors.expense,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              tooltip: 'Удалить операцию',
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints.tightFor(width: 40),
              icon: const Icon(Icons.delete_outline, color: Colors.red),
              onPressed: () {
                setState(() {
                  wallet.remove(operation);
                });
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xB05F4D79),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Новая операция',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _nameController,
              style: const TextStyle(color: Colors.white),
              decoration: _fieldDecoration(
                label: 'Название',
                hint: 'Например: Продукты',
                icon: Icons.edit,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amountController,
              keyboardType: TextInputType.number,
              style: const TextStyle(color: Colors.white),
              decoration: _fieldDecoration(
                label: 'Сумма, сом',
                hint: '0',
                icon: Icons.credit_card,
              ),
            ),
            const SizedBox(height: 8),
            Material(
              color: Colors.transparent,
              child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text(
                  'Это доход',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                value: isIncome,
                activeTrackColor: const Color(0xFF9A4DFF),
                onChanged: (value) {
                  setState(() {
                    isIncome = value;
                  });
                },
              ),
            ),
            if (!isIncome)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: expenseCategories.map(_buildCategoryChip).toList(),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8244E8),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                onPressed: addOperation,
                child: const Text(
                  'Добавить',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryChip(String category) {
    final selected = selectedCategory == category;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: () {
          setState(() {
            selectedCategory = category;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: selected
                ? const Color(0xFF8750C8)
                : Colors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: Colors.white.withValues(alpha: selected ? 0.22 : 0.12),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                categoryIcons[category] ?? Icons.category,
                size: 18,
                color: Colors.white,
              ),
              const SizedBox(width: 8),
              Text(category, style: const TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    required String hint,
    required IconData icon,
  }) {
    final borderColor = Colors.white.withValues(alpha: 0.42);
    final outline = OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: borderColor),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: const TextStyle(color: Colors.white70),
      hintStyle: TextStyle(color: Colors.white.withValues(alpha: 0.55)),
      prefixIcon: Icon(icon, color: Colors.white70),
      enabledBorder: outline,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.white, width: 1.5),
      ),
    );
  }

  String _formatAmount(double amount) {
    return amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
  }
}

class _WalletBackgroundPainter extends CustomPainter {
  const _WalletBackgroundPainter();

  static const _sparklePositions = [
    Offset(0.06, 0.08),
    Offset(0.18, 0.31),
    Offset(0.32, 0.13),
    Offset(0.47, 0.42),
    Offset(0.65, 0.12),
    Offset(0.82, 0.32),
    Offset(0.95, 0.09),
    Offset(0.12, 0.69),
    Offset(0.38, 0.84),
    Offset(0.58, 0.67),
    Offset(0.76, 0.91),
    Offset(0.91, 0.68),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    canvas.drawRect(
      bounds,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF170D2A), Color(0xFF24113F), Color(0xFF120B23)],
        ).createShader(bounds),
    );

    final glowBounds = Rect.fromCircle(
      center: Offset(size.width * 0.8, size.height * 0.2),
      radius: size.width * 0.62,
    );
    canvas.drawCircle(
      glowBounds.center,
      glowBounds.width / 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFF8A4FC1).withValues(alpha: 0.22),
            const Color(0xFF8A4FC1).withValues(alpha: 0),
          ],
        ).createShader(glowBounds),
    );

    for (var index = 0; index < _sparklePositions.length; index++) {
      final position = _sparklePositions[index];
      final center = Offset(
        size.width * position.dx,
        size.height * position.dy,
      );
      final radius = index % 3 == 0 ? 7.0 : 3.5;
      final opacity = index % 3 == 0 ? 0.5 : 0.28;
      _drawSparkle(
        canvas,
        center,
        radius,
        Paint()..color = const Color(0xFFC9A3FF).withValues(alpha: opacity),
      );
    }
  }

  void _drawSparkle(Canvas canvas, Offset center, double radius, Paint paint) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(
        center.dx + radius * 0.18,
        center.dy - radius * 0.18,
        center.dx + radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx + radius * 0.18,
        center.dy + radius * 0.18,
        center.dx,
        center.dy + radius,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.18,
        center.dy + radius * 0.18,
        center.dx - radius,
        center.dy,
      )
      ..quadraticBezierTo(
        center.dx - radius * 0.18,
        center.dy - radius * 0.18,
        center.dx,
        center.dy - radius,
      )
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _WalletBackgroundPainter oldDelegate) => false;
}
