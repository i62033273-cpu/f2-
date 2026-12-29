import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class ExpenseCategoryStats extends StatelessWidget {
  final Map<String, int> expenses;

  const ExpenseCategoryStats({super.key, required this.expenses});

  @override
  Widget build(BuildContext context) {
    final entries = expenses.entries.where((entry) => entry.value > 0).toList()
      ..sort((first, second) => second.value.compareTo(first.value));
    if (entries.isEmpty) {
      return const SizedBox.shrink();
    }

    final total = entries.fold<int>(0, (sum, entry) => sum + entry.value);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xB05F4D79),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Расходы по категориям',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          for (var index = 0; index < entries.length; index++) ...[
            if (index > 0) const SizedBox(height: 14),
            _categoryRow(entries[index], total),
          ],
        ],
      ),
    );
  }

  Widget _categoryRow(MapEntry<String, int> entry, int total) {
    final remainder = total - entry.value;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                entry.key,
                style: const TextStyle(color: Colors.white),
              ),
            ),
            Text(
              '${entry.value} сом',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 7),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              Expanded(
                flex: entry.value,
                child: Container(height: 8, color: AppColors.secondary),
              ),
              if (remainder > 0)
                Expanded(
                  flex: remainder,
                  child: Container(
                    height: 8,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
