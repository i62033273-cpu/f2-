import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BalanceCard extends StatelessWidget {
  final double balance;
  final double income;
  final double expense;

  const BalanceCard({
    super.key,
    required this.balance,
    required this.income,
    required this.expense,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardHeight = (constraints.maxWidth * 0.3)
            .clamp(210.0, 306.0)
            .toDouble();
        final balanceFontSize = (constraints.maxWidth * 0.065)
            .clamp(28.0, 64.0)
            .toDouble();
        final detailFontSize = (constraints.maxWidth * 0.024)
            .clamp(14.0, 22.0)
            .toDouble();

        return Container(
          width: double.infinity,
          height: cardHeight,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF40216F), Color(0xFF7541B8), Color(0xFFAA68DE)],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withValues(alpha: 0.3),
                blurRadius: 15,
                offset: const Offset(0, 7),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: FractionallySizedBox(
                    widthFactor: 0.58,
                    heightFactor: 1,
                    child: ShaderMask(
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.transparent, Colors.white],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: Image.asset(
                        'assets/images/frog_card_background.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.bottomCenter,
                        excludeFromSemantics: true,
                      ),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primary.withValues(alpha: 0.94),
                          AppColors.primary.withValues(alpha: 0.78),
                          AppColors.secondary.withValues(alpha: 0.48),
                        ],
                        stops: const [0, 0.58, 1],
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: -54,
                  right: -36,
                  child: Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  right: 68,
                  bottom: -82,
                  child: Container(
                    width: 136,
                    height: 136,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.16),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 20,
                  right: 22,
                  child: Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: Colors.white.withValues(alpha: 0.72),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 18,
                  ),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: 0.64,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Баланс',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            '${_formatAmount(balance)} сом',
                            maxLines: 1,
                            softWrap: false,
                            style: TextStyle(
                              color: balance < 0
                                  ? Colors.orangeAccent
                                  : Colors.white,
                              fontSize: balanceFontSize,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              Expanded(
                                child: _info(
                                  '↓ Доходы',
                                  income,
                                  Colors.greenAccent,
                                  detailFontSize,
                                ),
                              ),
                              Container(
                                width: 1,
                                height: 46,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                color: Colors.white.withValues(alpha: 0.22),
                              ),
                              Expanded(
                                child: _info(
                                  '↑ Расходы',
                                  expense,
                                  Colors.redAccent,
                                  detailFontSize,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _info(String title, double amount, Color color, double fontSize) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          maxLines: 1,
          style: TextStyle(color: Colors.white70, fontSize: fontSize),
        ),
        const SizedBox(height: 4),
        Text(
          '${_formatAmount(amount)} сом',
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  String _formatAmount(double amount) {
    return amount == amount.roundToDouble()
        ? amount.toStringAsFixed(0)
        : amount.toStringAsFixed(2);
  }
}
