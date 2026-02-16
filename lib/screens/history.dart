import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'day_detail.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final _myBox = Hive.box('my_data');

  Map<String, List<Map<String, dynamic>>> groupedHistory = {};

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  void _loadHistory() {
    String? startStr = _myBox.get('start_date');
    if (startStr == null) return;

    // --- BAGIAN INI YANG DISAMAKAN DENGAN DASHBOARD ---

    // 1. Ambil data mentah
    DateTime startRaw = DateTime.parse(startStr);
    DateTime now = DateTime.now();

    // 2. "Cuci" Tanggalnya (Reset jam jadi 00:00:00)
    // Ini kuncinya agar History tidak stuck di hari kemarin
    DateTime startDate = DateTime(startRaw.year, startRaw.month, startRaw.day);
    DateTime today = DateTime(now.year, now.month, now.day);

    // 3. Hitung selisih murni antar tanggal
    int totalDaysDiff = today.difference(startDate).inDays;

    // --------------------------------------------------

    Map<String, List<Map<String, dynamic>>> tempGroup = {};

    // Loop dari hari terakhir (hari ini) mundur ke hari pertama
    for (int i = totalDaysDiff; i >= 0; i--) {
      DateTime targetDate = startDate.add(Duration(days: i));
      String key = "${targetDate.year}-${targetDate.month}-${targetDate.day}";

      bool cardio = _myBox.get('${key}_cardio') ?? false;
      bool workout = _myBox.get('${key}_workout') ?? false;

      String monthKey = _getMonthYear(targetDate);

      Map<String, dynamic> itemData = {
        "date": targetDate,
        "dayNum": i + 1, // +1 agar mulai dari Hari 1, bukan 0
        "cardio": cardio,
        "workout": workout,
      };

      if (!tempGroup.containsKey(monthKey)) {
        tempGroup[monthKey] = [];
      }
      tempGroup[monthKey]!.add(itemData);
    }

    setState(() {
      groupedHistory = tempGroup;
    });
  }

  String _getMonthYear(DateTime date) {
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
    return "${months[date.month - 1]} ${date.year}";
  }

  String _formatDateItem(DateTime date) {
    List<String> days = [
      "Senin",
      "Selasa",
      "Rabu",
      "Kamis",
      "Jumat",
      "Sabtu",
      "Minggu",
    ];
    List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "Mei",
      "Jun",
      "Jul",
      "Agu",
      "Sep",
      "Okt",
      "Nov",
      "Des",
    ];

    return "${days[date.weekday - 1]}, ${date.day} ${months[date.month - 1]}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      appBar: AppBar(
        title: const Text(
          "Riwayat Perjalanan",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: groupedHistory.isEmpty
          ? const Center(child: Text("Belum ada riwayat."))
          : ListView.builder(
              padding: const EdgeInsets.all(20),
              itemCount: groupedHistory.keys.length,
              itemBuilder: (context, index) {
                String monthKey = groupedHistory.keys.elementAt(index);
                List<Map<String, dynamic>> daysInMonth =
                    groupedHistory[monthKey]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 15.0,
                        horizontal: 5,
                      ),
                      child: Text(
                        monthKey,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2E7D32),
                        ),
                      ),
                    ),
                    ...daysInMonth.map((item) {
                      bool isPerfect = item['cardio'] && item['workout'];

                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => DayDetailScreen(
                                date: item['date'],
                                dayNumber: item['dayNum'],
                              ),
                            ),
                          ).then((_) => _loadHistory());
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isPerfect
                                  ? Colors.green.shade200
                                  : Colors.grey.shade100,
                              width: isPerfect ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.02),
                                blurRadius: 5,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFE8F5E9),
                                  shape: BoxShape.circle,
                                ),
                                child: Center(
                                  child: Text(
                                    "${item['dayNum']}",
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2E7D32),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 15),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatDateItem(item['date']),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    if (!isPerfect &&
                                        (!item['cardio'] && !item['workout']))
                                      const Text(
                                        "Belum latihan",
                                        style: TextStyle(
                                          fontSize: 10,
                                          color: Colors.grey,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  _buildDot(
                                    item['workout'],
                                    const Color(0xFF2E7D32),
                                  ),
                                  const SizedBox(width: 6),
                                  _buildDot(
                                    item['cardio'],
                                    const Color(0xFFDCEDC8),
                                  ),
                                  const SizedBox(width: 10),
                                  const Icon(
                                    Icons.chevron_right,
                                    color: Colors.grey,
                                    size: 18,
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ],
                );
              },
            ),
    );
  }

  Widget _buildDot(bool isActive, Color color) {
    return Container(
      width: 12,
      height: 12,
      decoration: BoxDecoration(
        color: isActive ? color : Colors.grey[200],
        shape: BoxShape.circle,
      ),
    );
  }
}
