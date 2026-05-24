import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/schedule_service.dart';
import '../widgets/custom_search_bar.dart';
import '../widgets/result_card.dart';
import '../providers/favorites_provider.dart';
import '../providers/theme_provider.dart';
import 'schedule_screen.dart';

class SearchScreen extends StatefulWidget {
  final ScheduleService scheduleService;

  const SearchScreen({Key? key, required this.scheduleService}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  List<Map<String, dynamic>> _results = [];
  bool _isLoading = false;
  String? _error;

  Future<void> _onSearch(String query) async {
    if (query.isEmpty) {
      setState(() => _results = []);
      return;
    }

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final results = await widget.scheduleService.unifiedSearch(query);
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  void _onSelectEntity(Map<String, dynamic> entity) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ScheduleScreen(
          entityId: entity['id'].toString(),
          entityType: entity['searchType'],
          entityName: entity['displayName'],
          scheduleService: widget.scheduleService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final favoritesProvider = context.watch<FavoritesProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Расписание ФА'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(
              context.watch<ThemeProvider>().isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeProvider>().toggleTheme(),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(80),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                CustomSearchBar(
                  hintText: 'Поиск группы или преподавателя...',
                  onSearch: _onSearch,
                  isLoading: _isLoading,
                ),
                const SizedBox(height: 8),
                Text(
                  'Введите минимум 3 символа',
                  style: TextStyle(fontSize: 12, color: isDark ? Colors.grey.shade400 : Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
      body: _buildBody(favoritesProvider, isDark),
    );
  }

  Widget _buildBody(FavoritesProvider favoritesProvider, bool isDark) {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(_error!),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => _onSearch(''),
              child: const Text('Повторить'),
            ),
          ],
        ),
      );
    }

    if (_results.isEmpty && !_isLoading) {
      if (favoritesProvider.favorites.isNotEmpty) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Text(
                'Избранное',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : Colors.grey.shade800,
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: favoritesProvider.favorites.length,
                itemBuilder: (context, index) {
                  final fav = favoritesProvider.favorites[index];
                  return ResultCard(
                    title: fav.name,
                    subtitle: fav.type == 'group' ? 'Группа' : 'Преподаватель',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ScheduleScreen(
                            entityId: fav.id,
                            entityType: fav.type,
                            entityName: fav.name,
                            scheduleService: widget.scheduleService,
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        );
      }

      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search, size: 64, color: isDark ? Colors.grey.shade600 : Colors.grey.shade400),
            const SizedBox(height: 16),
            Text(
              'Введите название группы или фамилию преподавателя',
              style: TextStyle(color: isDark ? Colors.grey.shade500 : Colors.grey.shade600),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: _results.length,
      itemBuilder: (context, index) {
        final item = _results[index];
        return ResultCard(
          title: item['displayName'],
          subtitle: item['subtitle'],
          onTap: () => _onSelectEntity(item),
        );
      },
    );
  }
}