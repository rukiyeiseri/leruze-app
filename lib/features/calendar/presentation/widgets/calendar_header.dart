import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/themes/app_theme.dart';

class CalendarHeader extends StatelessWidget {
  final DateTime viewMonth;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const CalendarHeader({
    super.key,
    required this.viewMonth,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMMM\nyyyy', 'tr_TR');
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TAKVİM',
                  style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: AppColors.warningYellow,
                      letterSpacing: 1.2),
                ),
                const SizedBox(height: 4),
                Text('Harcama\nTakvimi',
                    style: Theme.of(context).textTheme.headlineLarge),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                GestureDetector(
                  onTap: onPrev,
                  child: const Icon(Icons.chevron_left_rounded,
                      size: 18, color: AppColors.secondary),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    fmt.format(viewMonth),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        height: 1.3),
                  ),
                ),
                GestureDetector(
                  onTap: onNext,
                  child: const Icon(Icons.chevron_right_rounded,
                      size: 18, color: AppColors.secondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
