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
    Key? key,
    required this.entityId,
    required this.entityType,
    required this.entityName,
    required this.scheduleService,
  }) : super(key: key);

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
        _isLoading =