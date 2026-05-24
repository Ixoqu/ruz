import 'package:flutter/material.dart';
import '../models/lesson.dart';

class LessonCard extends StatelessWidget {
  final Lesson lesson;
  final bool showGroup;

  const LessonCard({Key? key, required this.lesson, this.showGroup = false}) : super(key: key);

  (Color bgColor, Color textColor, IconData icon) _getTypeStyle() {
    final type = lesson.lessonType.toLowerCase();

    if (type.contains('лекц')) {
      return (Colors.blue.shade50, Colors.blue.shade700, Icons.menu_book);
    } else if (type.contains('практик') || type.contains('семинар')) {
      return (Colors.green.shade50, Colors.green.shade700, Icons.people);
    } else if (type.contains('лабор')) {
      return (Colors.orange.shade50, Colors.orange.shade700, Icons.science);
    } else if (type.contains('зачет') || type.contains('экзамен')) {
      return (Colors.red.shade50, Colors.red.shade700, Icons.assignment_turned_in);
    }
    return (Colors.grey.shade100, Colors.grey.shade700, Icons.school);
  }

  @override
  Widget build(BuildContext context) {
    final typeStyle = _getTypeStyle();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.grey.withOpacity(0.1) : Colors.grey.shade100,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.blue.shade400, Colors.blue.shade700],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    lesson.pairNumberDisplay.isNotEmpty ? lesson.pairNumberDisplay : 'Пара',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Icon(Icons.access_time, size: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                const SizedBox(width: 4),
                Text(
                  lesson.formattedTime,
                  style: TextStyle(
                    fontSize: 13,
                    color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              lesson.discipline,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : Colors.grey.shade900,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: typeStyle.$1,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: typeStyle.$2.withOpacity(0.3)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(typeStyle.$3, size: 14, color: typeStyle.$2),
                  const SizedBox(width: 6),
                  Text(
                    lesson.lessonType.isNotEmpty ? lesson.lessonType : 'Занятие',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: typeStyle.$2,
                    ),
                  ),
                ],
              ),
            ),
            if (showGroup && lesson.groupName != null && lesson.groupName!.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.group, size: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lesson.groupName!,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            if (!showGroup && lesson.lecturerDisplay.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.school, size: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lesson.lecturerDisplay,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.grey.shade200 : Colors.grey.shade800,
                          ),
                        ),
                        if (lesson.lecturerRank != null && lesson.lecturerRank!.isNotEmpty)
                          Text(
                            lesson.lecturerRank!,
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.grey.shade500 : Colors.grey.shade500,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
            if (lesson.location.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.location_on, size: 14, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      lesson.location,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.grey.shade300 : Colors.grey.shade600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}