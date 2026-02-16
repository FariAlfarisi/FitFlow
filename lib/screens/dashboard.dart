import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:google_fonts/google_fonts.dart';
import 'history.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _myBox = Hive.box('my_data');

  late DateTime startDate;
  bool isCardioDone = false;
  bool isWorkoutDone = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    if (_myBox.get('start_date') == null) {
      DateTime startDay = DateTime.now().subtract(const Duration(days: 12));

      _myBox.put('start_date', startDay.toIso8601String());
      startDate = startDay;
    } else {
      startDate = DateTime.parse(_myBox.get('start_date'));
    }

    String todayKey = _getTodayKey();

    setState(() {
      isCardioDone = _myBox.get('${todayKey}_cardio') ?? false;
      isWorkoutDone = _myBox.get('${todayKey}_workout') ?? false;
    });
  }

  void _toggleCardio() {
    setState(() => isCardioDone = !isCardioDone);
    _myBox.put('${_getTodayKey()}_cardio', isCardioDone);
  }

  void _toggleWorkout() {
    setState(() => isWorkoutDone = !isWorkoutDone);
    _myBox.put('${_getTodayKey()}_workout', isWorkoutDone);
  }

  String _getTodayKey() {
    DateTime now = DateTime.now();
    return "${now.year}-${now.month}-${now.day}";
  }

  int get dayNumber {
    final now = DateTime.now();
    final dateNow = DateTime(now.year, now.month, now.day);
    final dateStart = DateTime(startDate.year, startDate.month, startDate.day);
    return dateNow.difference(dateStart).inDays + 1;
  }

  String get todaysWorkout {
    return dayNumber % 2 != 0 ? "Upper Body" : "ABS";
  }

  String get todaysDoWorkout {
    return dayNumber % 2 != 0
        ? "Push Up & Wide Push Up 15-50x"
        : "Sit Up & Crunch 30-60x\n+ Plank 30-60 Detik";
  }

  @override
  Widget build(BuildContext context) {
    double progress = 0.0;
    if (isCardioDone && isWorkoutDone) {
      progress = 1.0;
    } else if (isCardioDone || isWorkoutDone) {
      progress = 0.5;
    }

    return Scaffold(
      backgroundColor: const Color(0xFF2E7D32),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Container(
                        width: 50,
                        height: 50,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE1F0D7),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(0.0),
                          child: Image.asset(
                            'assets/logo_nobg.png',
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "FitFlow",
                              style: GoogleFonts.outfit(
                                fontSize: 24,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: -0.5,
                              ),
                            ),
                            Text(
                              "Hari ke-$dayNumber",
                              style: GoogleFonts.outfit(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HistoryScreen(),
                      ),
                    ).then((_) => _loadData());
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.history_rounded,
                      color: Colors.black,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                color: Color(0xFFFAFAFA),
                borderRadius: BorderRadius.only(topLeft: Radius.circular(40)),
              ),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Fokus Hari Ini",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.black54,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Expanded(
                      child: Column(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Row(
                              children: [
                                Expanded(
                                  child: _buildBentoCard(
                                    color: const Color(0xFF2E7D32),
                                    title: todaysWorkout,
                                    subtitle: todaysDoWorkout,
                                    icon: Icons.fitness_center,
                                    isDone: isWorkoutDone,
                                    textColor: Colors.white,
                                    onTap: _toggleWorkout,
                                  ),
                                ),
                                const SizedBox(width: 15),
                                Expanded(
                                  child: _buildBentoCard(
                                    color: const Color(0xFFDCEDC8),
                                    title: "Kardio",
                                    subtitle: "30 Menit",
                                    icon: Icons.directions_run,
                                    isDone: isCardioDone,
                                    textColor: Colors.black87,
                                    onTap: _toggleCardio,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 15),
                          Expanded(
                            flex: 2,
                            child: Container(
                              width: double.infinity,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(32),
                                border: Border.all(color: Colors.grey.shade200),
                              ),
                              clipBehavior: Clip.hardEdge,
                              child: SingleChildScrollView(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "Progress Harian",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    LinearProgressIndicator(
                                      value: progress,
                                      backgroundColor: Colors.grey[100],
                                      color: const Color(0xFF2E7D32),
                                      minHeight: 10,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      progress == 1.0
                                          ? "Luar biasa! Target hari ini tuntas."
                                          : "Selesaikan Workout hari ini.",
                                      style: TextStyle(
                                        color: Colors.grey[500],
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBentoCard({
    required Color color,
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDone,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(32),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isDone ? Icons.check : icon,
                  color: textColor,
                  size: 20,
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1.1,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  isDone ? "Selesai" : subtitle,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.2,
                    color: textColor.withOpacity(0.9),
                  ),
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
