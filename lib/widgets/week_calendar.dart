import 'package:flutter/material.dart';

class WeekCalendar extends StatelessWidget {
  final DateTime currentStart;
  final VoidCallback onPrevWeek;
  final VoidCallback onNextWeek;

  const WeekCalendar({
    Key? key,
    required this.currentStart,
    required this.onPrevWeek,
    required this.onNextWeek,
  }) : super(key: key);

  String _formatDateFull(DateTime date) {
    const months = [
      'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  String _getWeekRange() {
    final monday = currentStart.subtract(Duration(days: currentStart.weekday - 1));
    final sunday = monday.add(const Duration(days: 6));
    return '${_formatDateFull(monday)} — ${_formatDateFull(sunday)}';
  }

  String _getWeekType() {
    final now = DateTime.now();
    DateTime academicYearStart;
    if (now.month >= 9) {
      academicYearStart = DateTime(now.year, 9, 1);
    } else {
      academicYearStart = DateTime(now.year - 1, 9, 1);
    }

    while (academicYearStart.weekday != 1) {
      academicYearStart = academicYearStart.subtract(const Duration(days: 1));
    }

    final currentMonday = currentStart.subtract(Duration(days: currentStart.weekday - 1));
    final difference = currentMonday.difference(academicYearStart).inDays;
    final weekNumber = (difference / 7).floor() + 1;
    final isEven = weekNumber % 2 == 0;
    return isEven ? 'Четная неделя' : 'Нечетная неделя';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black12 : Colors.grey.shade200,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onPrevWeek,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.withOpacity(0.2) : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chevron_left,
                      color: isDark ? Colors.grey.shade300 : Colors.blue.shade700,
                    ),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isDark
                        ? [Colors.blue.shade600, Colors.blue.shade800]
                        : [Colors.blue.shade400, Colors.blue.shade700],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  _getWeekRange(),
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: Colors.white,
                  ),
                ),
              ),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: onNextWeek,
                  borderRadius: BorderRadius.circular(30),
                  child: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.withOpacity(0.2) : Colors.grey.shade100,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.chevron_right,
                      color: isDark ? Colors.grey.shade300 : Colors.blue.shade700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _getWeekType(),
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.blue.shade300 : Colors.blue.shade600,
            ),
          ),
        ],
      ),
    );
  }
}