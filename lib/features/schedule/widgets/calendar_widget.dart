// =====================================================================
// calendar_widget.dart — kalender bulanan interaktif untuk jadwal belajar
// =====================================================================

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_spacing.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/widgets/section_card.dart';

class StudyCalendarWidget extends StatelessWidget {
  const StudyCalendarWidget({
    super.key,
    required this.focusedMonth,
    required this.selectedDate,
    required this.scheduledDays,
    required this.onSelectDate,
    required this.onChangeMonth,
  });

  final DateTime focusedMonth;
  final DateTime selectedDate;
  final Set<int> scheduledDays;
  final ValueChanged<DateTime> onSelectDate;
  final ValueChanged<DateTime> onChangeMonth;

  static const _monthNames = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  static const _weekdays = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

  @override
  Widget build(BuildContext context) {
    final c = context.cc;
    final firstDay = DateTime(focusedMonth.year, focusedMonth.month, 1);
    final daysInMonth =
        DateTime(focusedMonth.year, focusedMonth.month + 1, 0).day;
    final leadingBlanks = firstDay.weekday - 1; // Senin = 0
    final totalCells = leadingBlanks + daysInMonth;
    final rowCount = (totalCells / 7).ceil();
    final today = Helpers.dayOnly(DateTime.now());
    final selectedDay = Helpers.dayOnly(selectedDate);

    return SectionCard(
      title: '${_monthNames[focusedMonth.month - 1]} ${focusedMonth.year}',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            onPressed: () => onChangeMonth(
              DateTime(focusedMonth.year, focusedMonth.month - 1, 1),
            ),
            icon: Icon(Icons.chevron_left_rounded, color: c.textPrimary),
          ),
          TextButton(
            onPressed: () {
              final now = DateTime.now();
              onChangeMonth(DateTime(now.year, now.month, 1));
              onSelectDate(DateTime(now.year, now.month, now.day));
            },
            child: const Text('Hari ini'),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            onPressed: () => onChangeMonth(
              DateTime(focusedMonth.year, focusedMonth.month + 1, 1),
            ),
            icon: Icon(Icons.chevron_right_rounded, color: c.textPrimary),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              for (final w in _weekdays)
                Expanded(
                  child: Center(
                    child: Text(w, style: AppTextStyles.caption(context)),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          for (var row = 0; row < rowCount; row++)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(
                      child: _buildDayCell(
                        context: context,
                        dayNumber: row * 7 + col - leadingBlanks + 1,
                        daysInMonth: daysInMonth,
                        today: today,
                        selectedDay: selectedDay,
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDayCell({
    required BuildContext context,
    required int dayNumber,
    required int daysInMonth,
    required DateTime today,
    required DateTime selectedDay,
  }) {
    if (dayNumber < 1 || dayNumber > daysInMonth) {
      return const SizedBox(height: 44);
    }

    final c = context.cc;
    final date = DateTime(focusedMonth.year, focusedMonth.month, dayNumber);
    final dateUtc = Helpers.dayOnly(date);
    final isSelected = dateUtc == selectedDay;
    final isToday = dateUtc == today;
    final hasEvent = scheduledDays.contains(dayNumber);

    return InkWell(
      borderRadius: BorderRadius.circular(AppSpacing.radiusInner),
      onTap: () => onSelectDate(date),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 2),
        decoration: BoxDecoration(
          color: isSelected
              ? c.accent
              : isToday
                  ? context.cs.primary.withAlpha(42)
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: isToday && !isSelected
              ? Border.all(color: context.cs.primary, width: 1.2)
              : null,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '$dayNumber',
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                color: isSelected ? c.onAccent : c.textPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: hasEvent
                    ? (isSelected ? c.onAccent : c.highlight)
                    : Colors.transparent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
