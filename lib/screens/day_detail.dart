import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

class DayDetailScreen extends StatefulWidget {
  final DateTime date;
  final int dayNumber;

  const DayDetailScreen({
    super.key,
    required this.date,
    required this.dayNumber,
  });

  @override
  State<DayDetailScreen> createState() => _DayDetailScreenState();
}

class _DayDetailScreenState extends State<DayDetailScreen> {
  final _myBox = Hive.box('my_data');
  bool isCardioDone = false;
  bool isWorkoutDone = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _getDateKey() {
    return "${widget.date.year}-${widget.date.month}-${widget.date.day}";
  }

  void _loadData() {
    String key = _getDateKey();
    setState(() {
      isCardioDone = _myBox.get('${key}_cardio') ?? false;
      isWorkoutDone = _myBox.get('${key}_workout') ?? false;
    });
  }

  void _toggleCardio() {
    setState(() => isCardioDone = !isCardioDone);
    _myBox.put('${_getDateKey()}_cardio', isCardioDone);
  }

  void _toggleWorkout() {
    setState(() => isWorkoutDone = !isWorkoutDone);
    _myBox.put('${_getDateKey()}_workout', isWorkoutDone);
  }

  String get workoutTitle {
    return widget.dayNumber % 2 != 0 ? "Upper Body" : "ABS";
  }

  String get workoutDetail {
    return widget.dayNumber % 2 != 0
        ? "Push Up & Wide Push Up 15-50x"
        : "Sit Up & Crunch 30-60x\n+ Plank 30-60 Detik";
  }

  String _formatDate(DateTime date) {
    List<String> months = [
      "Januari",
      "Februari",
      "Maret",
      "April",
      "Mei",
      "Juni",
      "Juli",
      "Agustus",
      "September",
      "Oktober",
      "November",
      "Desember",
    ];
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: Column(
          children: [
            Text(
              "Hari ke-${widget.dayNumber}",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Text(
              _formatDate(widget.date),
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            _buildEditCard(
              title: workoutTitle,
              subtitle: workoutDetail,
              icon: Icons.fitness_center,
              isDone: isWorkoutDone,
              color: const Color(0xFF2E7D32),
              textColor: Colors.white,
              onTap: _toggleWorkout,
            ),
            const SizedBox(height: 15),

            _buildEditCard(
              title: "Kardio",
              subtitle: "30 Menit",
              icon: Icons.directions_run,
              isDone: isCardioDone,
              color: const Color(0xFFDCEDC8),
              textColor: Colors.black87,
              onTap: _toggleCardio,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isDone,
    required Color color,
    required Color textColor,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: textColor.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.3),
                shape: BoxShape.circle,
              ),
              child: Icon(
                isDone ? Icons.check : icon,
                color: textColor,
                size: 24,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
