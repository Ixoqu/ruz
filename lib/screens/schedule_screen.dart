import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/schedule_service.dart';
import '../models/lesson.dart';
import '../widgets/week_calendar.dart';
import '../widgets/lesson_card.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';

class ScheduleScreen extends StatefulWidget {
  final String entityId;
  final String entityType;
  final String entityName;
  final ScheduleService scheduleService;

  const ScheduleScreen({
    super.key,
    required this.entityId,
    required this.entityType,
    required this.entityName,
    required this.scheduleService,
  });

  @override
  State<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends State<ScheduleScreen> {
  List<Lesson> _lessons = [];
  bool _isLoading = true;
  String? _error;
  DateTime _currentWeekStart = DateTime.now();

  @override
  void initState() {
    super.initState();
    _loadSchedule();
  }

  Future<void> _loadSchedule() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final monday = _currentWeekStart.subtract(Duration(days: _currentWeekStart.weekday - 1));
      final sunday = monday.add(const Duration(days: 6));

      final lessons = await widget.scheduleService.fetchSchedule(
        entityId: widget.entityId,
        entityType: widget.entityType,
        startDate: monday,
        endDate: sunday,
      );

      final sorted = List<Lesson>.from(lessons)..sort((a, b) {
        if (a.date != b.date) return a.date.compareTo(b.date);
        final pairA = a.lessonNumberStart ?? 999;
        final pairB = b.lessonNumberStart ?? 999;
        return pairA.compareTo(pairB);
      });

      setState(() {
        _lessons = sorted;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _changeWeek(int offset) {
    setState(() {
      _currentWeekStart = _currentWeekStart.add(Duration(days: offset * 7));
    });
    _loadSchedule();
  }

  Map<String, List<Lesson>> _groupLessonsByDay() {
    final Map<String, List<Lesson>> grouped = {};
    for (var lesson in _lessons) {
      if (!grouped.containsKey(lesson.date)) {
        grouped[lesson.date] = [];
      }
      grouped[lesson.date]!.add(lesson);
    }
    return grouped;
  }

  List<DateTime> _getAllDaysOfWeek(DateTime monday) {
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  String _getDayOfWeekString(DateTime date) {
    const weekdays = ['Понедельник', 'Вторник', 'Среда', 'Четверг', 'Пятница', 'Суббота', 'Воскресенье'];
    return weekdays[date.weekday - 1];
  }

  void _toggleFavorite(FavoritesProvider provider) {
    if (provider.isFavorite(widget.entityId)) {
      provider.removeFavorite(widget.entityId);
    } else {
      provider.addFavorite(FavoriteGroup(
        id: widget.entityId,
        name: widget.entityName,
        type: widget.entityType,
      ));
    }
  }

  String _formatDate(DateTime date) {
    const months = [
      'января', 'февраля', 'марта', 'апреля', 'мая', 'июня',
      'июля', 'августа', 'сентября', 'октября', 'ноября', 'декабря'
    ];
    return '${date.day} ${months[date.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoritesProvider = context.watch<FavoritesProvider>();
    final isFavorite = favoritesProvider.isFavorite(widget.entityId);
    final showGroup = widget.entityType == 'person';

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(widget.entityName, style: const TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: Icon(isFavorite ? Icons.star : Icons.star_border, color: isFavorite ? Colors.amber : null),
            onPressed: () => _toggleFavorite(favoritesProvider),
          ),
          IconButton(
            icon: Icon(context.watch<ThemeProvider>().isDarkMode ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
        ],
      ),
      body: Column(
        children: [
          WeekCalendar(
            currentStart: _currentWeekStart,
            onPrevWeek: () => _changeWeek(-1),
            onNextWeek: () => _changeWeek(1),
          ),
          Expanded(child: _buildBody(showGroup, isDark)),
        ],
      ),
    );
  }

  Widget _buildBody(bool showGroup, bool isDark) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: _loadSchedule, child: const Text('Повторить')),
          ],
        ),
      );
    }

    final monday = _currentWeekStart.subtract(Duration(days: _currentWeekStart.weekday - 1));
    final allDays = _getAllDaysOfWeek(monday);
    final grouped = _groupLessonsByDay();

    return ListView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: 7,
      itemBuilder: (context, index) {
        final date = allDays[index];
        final dateKey = date.toIso8601String().split('T')[0];
        final dayLessons = grouped[dateKey] ?? [];
        final isToday = date.year == DateTime.now().year &&
            date.month == DateTime.now().month &&
            date.day == DateTime.now().day;

        return Container(
          margin: const EdgeInsets.only(bottom: 16),
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: isToday
                      ? (isDark ? Colors.blue.withValues(alpha: 0.15) : Colors.blue.shade50)
                      : (isDark ? const Color(0xFF1E293B) : Colors.white),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isToday
                        ? (isDark ? Colors.blue.withValues(alpha: 0.5) : Colors.blue.shade200)
                        : (isDark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.shade200),
                    width: 1,
                  ),
                ),
                child: Row(
                  children: [
                    Text(
                      _getDayOfWeekString(date),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: isToday
                            ? (isDark ? Colors.blue.shade300 : Colors.blue.shade700)
                            : (isDark ? Colors.white : Colors.grey.shade800),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isToday
                            ? (isDark ? Colors.blue.withValues(alpha: 0.3) : Colors.blue.shade100)
                            : (isDark ? Colors.grey.withValues(alpha: 0.2) : Colors.grey.shade200),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        _formatDate(date),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isToday
                              ? (isDark ? Colors.blue.shade300 : Colors.blue.shade700)
                              : (isDark ? Colors.grey.shade300 : Colors.grey.shade700),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (dayLessons.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey.withValues(alpha: 0.2) : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${dayLessons.length} пар',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.grey.shade400 : Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    if (isToday) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(20)),
                        child: const Text('Сегодня', style: TextStyle(fontSize: 11, color: Colors.white, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 8),
              if (dayLessons.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF1E293B) : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: isDark ? Colors.grey.withValues(alpha: 0.1) : Colors.grey.shade100),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.free_breakfast, size: 48, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text('Сегодня пар нет', style: TextStyle(fontSize: 15, color: isDark ? Colors.grey.shade400 : Colors.grey.shade500)),
                      Text('Можно отдохнуть', style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade500 : Colors.grey.shade400)),
                    ],
                  ),
                )
              else
                ...dayLessons.map((lesson) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: LessonCard(lesson: lesson, showGroup: showGroup),
                )),
            ],
          ),
        );
      },
    );
  }
}