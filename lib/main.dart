import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(HabitTrackerApp(prefs: prefs));
}

class HabitTrackerApp extends StatelessWidget {
  final SharedPreferences prefs;

  const HabitTrackerApp({super.key, required this.prefs});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Günlük Takip',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Roboto',
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF3F4F6),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Colors.indigoAccent,
          foregroundColor: Colors.white,
          centerTitle: true,
        ),
      ),
      home: MainScreen(prefs: prefs),
    );
  }
}

// Alışkanlık Modeli
class Habit {
  final String id;
  final String title;
  final IconData icon;
  final Color color;

  Habit({
    required this.id,
    required this.title,
    required this.icon,
    required this.color,
  });
}

// Sabit Alışkanlık Listemiz
final List<Habit> _habits = [
  Habit(
    id: 'water',
    title: 'Su İçme (Bardak)',
    icon: Icons.local_drink,
    color: Colors.blueAccent,
  ),
  Habit(
    id: 'wash',
    title: 'El Yıkama',
    icon: Icons.clean_hands,
    color: Colors.teal,
  ),
  Habit(id: 'wc', title: 'Lavabo', icon: Icons.wc, color: Colors.orangeAccent),
  Habit(
    id: 'coffee',
    title: 'Kahve İçme',
    icon: Icons.coffee,
    color: Colors.brown,
  ),
];

class MainScreen extends StatefulWidget {
  final SharedPreferences prefs;

  const MainScreen({super.key, required this.prefs});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _currentIndex == 0
          ? TodayScreen(prefs: widget.prefs)
          : HistoryScreen(prefs: widget.prefs),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        selectedItemColor: Colors.indigoAccent,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.today), label: 'Bugün'),
          BottomNavigationBarItem(
            icon: Icon(Icons.show_chart),
            label: 'Geçmiş & Grafik',
          ),
        ],
      ),
    );
  }
}

class TodayScreen extends StatefulWidget {
  final SharedPreferences prefs;

  const TodayScreen({super.key, required this.prefs});

  @override
  State<TodayScreen> createState() => _TodayScreenState();
}

class _TodayScreenState extends State<TodayScreen> {
  late String todayDateString;

  @override
  void initState() {
    super.initState();
    todayDateString = DateFormat('yyyy-MM-dd').format(DateTime.now());
  }

  int _getCount(String habitId) {
    return widget.prefs.getInt('${habitId}_$todayDateString') ?? 0;
  }

  void _increment(String habitId) {
    int current = _getCount(habitId);
    widget.prefs.setInt('${habitId}_$todayDateString', current + 1);
    setState(() {});
  }

  void _decrement(String habitId) {
    int current = _getCount(habitId);
    if (current > 0) {
      widget.prefs.setInt('${habitId}_$todayDateString', current - 1);
      setState(() {});
    }
  }

  void _resetToday() {
    for (var habit in _habits) {
      widget.prefs.remove('${habit.id}_$todayDateString');
    }
    setState(() {});
  }

  // Geçmişteki 5 güne rastgele veri eklemek için geliştirici aracı (Sadece test için)
  void _addMockData() {
    final now = DateTime.now();
    for (int i = 1; i <= 6; i++) {
      final pastDate = DateFormat(
        'yyyy-MM-dd',
      ).format(now.subtract(Duration(days: i)));
      widget.prefs.setInt('water_$pastDate', 5 + (i % 3));
      widget.prefs.setInt('wash_$pastDate', 3 + (i % 4));
      widget.prefs.setInt('wc_$pastDate', 2 + (i % 2));
      widget.prefs.setInt('coffee_$pastDate', 1 + (i % 3));
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Test için geçmiş günlere rastgele veri eklendi.'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Bugünün Kayıtları',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.bug_report),
            tooltip: 'Sahte Gecmis Veri Ekle',
            onPressed: _addMockData,
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Günü Sıfırla',
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Günü Sıfırlamak İstiyor Musunuz?'),
                  content: const Text(
                    'Bugünlük tüm kayıtları sıfırlamak istiyor musunuz? İşlem geri alınamaz.',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('İptal'),
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                      ),
                      onPressed: () {
                        Navigator.pop(context);
                        _resetToday();
                      },
                      child: const Text(
                        'Sıfırla',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _habits.length,
        itemBuilder: (context, index) {
          final habit = _habits[index];
          final count = _getCount(habit.id);

          return Card(
            margin: const EdgeInsets.only(bottom: 16),
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: habit.color.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(habit.icon, color: habit.color, size: 32),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          habit.title,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Bugün: $count defa',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => _decrement(habit.id),
                        icon: const Icon(Icons.remove_circle_outline),
                        color: Colors.redAccent,
                        iconSize: 32,
                      ),
                      SizedBox(
                        width: 40,
                        child: Center(
                          child: Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => _increment(habit.id),
                        icon: const Icon(Icons.add_circle),
                        color: Colors.green.shade600,
                        iconSize: 32,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class HistoryScreen extends StatefulWidget {
  final SharedPreferences prefs;

  const HistoryScreen({super.key, required this.prefs});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  String _selectedHabitId = 'water';

  // Son 7 günün tarihlerini liste olarak al
  List<DateTime> _getLast7Days() {
    final now = DateTime.now();
    return List.generate(7, (index) => now.subtract(Duration(days: 6 - index)));
  }

  // Belirli bir gün ve alışkanlık için sayıyı getir
  int _getCountForDate(DateTime date, String habitId) {
    final dateString = DateFormat('yyyy-MM-dd').format(date);
    return widget.prefs.getInt('${habitId}_$dateString') ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    final days = _getLast7Days();
    final selectedHabit = _habits.firstWhere((h) => h.id == _selectedHabitId);

    // Grafik için barları oluştur
    List<BarChartGroupData> barGroups = [];
    int maxVal = 1;

    for (int i = 0; i < days.length; i++) {
      final val = _getCountForDate(days[i], _selectedHabitId);
      if (val > maxVal) maxVal = val;
      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: val.toDouble(),
              width: 20,
              color: selectedHabit.color,
              borderRadius: BorderRadius.circular(4),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Grafikler & Analiz',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Alışkanlık Seçici (Dropdown)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedHabitId,
                  isExpanded: true,
                  icon: const Icon(Icons.keyboard_arrow_down),
                  items: _habits.map((Habit habit) {
                    return DropdownMenuItem<String>(
                      value: habit.id,
                      child: Row(
                        children: [
                          Icon(habit.icon, color: habit.color, size: 20),
                          const SizedBox(width: 12),
                          Text(
                            habit.title,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() {
                        _selectedHabitId = newValue;
                      });
                    }
                  },
                ),
              ),
            ),
            const SizedBox(height: 30),
            // Çubuk Grafik (Bar Chart)
            Expanded(
              child: Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      maxY: (maxVal + 2).toDouble(),
                      barTouchData: BarTouchData(
                        touchTooltipData: BarTouchTooltipData(
                          tooltipMargin: 8,
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            return BarTooltipItem(
                              '${rod.toY.toInt()} defa',
                              const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            );
                          },
                        ),
                      ),
                      titlesData: FlTitlesData(
                        show: true,
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              final day = days[value.toInt()];
                              return SideTitleWidget(
                                axisSide: meta.axisSide,
                                space: 8,
                                child: Text(
                                  DateFormat('dd MMM').format(day),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (double value, TitleMeta meta) {
                              if (value == 0 || value % 2 != 0)
                                return const SizedBox.shrink();
                              return Text(
                                value.toInt().toString(),
                                style: TextStyle(
                                  color: Colors.grey.shade500,
                                  fontSize: 12,
                                ),
                              );
                            },
                          ),
                        ),
                        topTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                        rightTitles: AxisTitles(
                          sideTitles: SideTitles(showTitles: false),
                        ),
                      ),
                      gridData: FlGridData(
                        show: true,
                        drawVerticalLine: false,
                        horizontalInterval: 2,
                        getDrawingHorizontalLine: (value) =>
                            FlLine(color: Colors.grey.shade200, strokeWidth: 1),
                      ),
                      borderData: FlBorderData(show: false),
                      barGroups: barGroups,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Son 7 Günün Özeti',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
