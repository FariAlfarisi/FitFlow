import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:vibration/vibration.dart';

class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  Timer? _timer;
  Duration _selectedDuration = const Duration(minutes: 1);
  int _remainingSeconds = 60;
  bool _isRunning = false;
  bool _isFinished = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  void _playNotificationSound() async {
    bool? hasVibrator = await Vibration.hasVibrator();
    if (hasVibrator == true) {
      Vibration.vibrate(pattern: [0, 500, 300, 500]);
    }
    try {
      await _audioPlayer.play(AssetSource('alarm.wav'));
    } catch (e) {
      print("Gagal memutar suara: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Waktu Habis!")));
    }
  }

  void _showTimePicker() {
    if (_isRunning) return;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext builder) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(30),
              topRight: Radius.circular(30),
            ),
          ),
          height: 350,
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 200,
                child: CupertinoTimerPicker(
                  mode: CupertinoTimerPickerMode.hms,
                  initialTimerDuration: _selectedDuration,
                  onTimerDurationChanged: (Duration newDuration) {
                    setState(() {
                      _selectedDuration = newDuration;
                      _remainingSeconds = newDuration.inSeconds;
                      _isFinished = false;
                    });
                  },
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2E7D32),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                ),
                child: const Text("Set Waktu"),
              ),
            ],
          ),
        );
      },
    );
  }

  void _toggleTimer() {
    if (_remainingSeconds == 0) {
      _showTimePicker();
      return;
    }
    if (_isRunning) {
      _timer?.cancel();
      setState(() => _isRunning = false);
    } else {
      setState(() {
        _isRunning = true;
        _isFinished = false;
      });
      _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (_remainingSeconds > 0) {
          setState(() => _remainingSeconds--);
        } else {
          _timer?.cancel();

          _playNotificationSound();

          setState(() {
            _isRunning = false;
            _isFinished = true;
          });
        }
      });
    }
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isFinished = false;
      _remainingSeconds = _selectedDuration.inSeconds;
    });
  }

  @override
  Widget build(BuildContext context) {
    int h = _remainingSeconds ~/ 3600;
    int m = (_remainingSeconds % 3600) ~/ 60;
    int s = _remainingSeconds % 60;

    return Scaffold(
      backgroundColor: const Color(0xFFFAFAFA),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              GestureDetector(
                onTap: _showTimePicker,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildTimeRow(h, "h", isActive: h > 0),
                    _buildTimeRow(m, "m", isActive: m > 0 || h > 0),
                    _buildTimeRow(s, "s", isActive: true, isSeconds: true),
                  ],
                ),
              ),
              if (!_isRunning && !_isFinished)
                Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: Text(
                    "Ketuk angka untuk ubah",
                    style: TextStyle(color: Colors.grey[400], fontSize: 12),
                  ),
                ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildCircleButton(
                    icon: Icons.refresh,
                    onTap: _resetTimer,
                    bgColor: Colors.white,
                    iconColor: Colors.grey,
                    hasBorder: true,
                  ),
                  const SizedBox(width: 30),
                  _buildCircleButton(
                    icon: _isRunning
                        ? Icons.pause_rounded
                        : Icons.play_arrow_rounded,
                    onTap: _toggleTimer,
                    bgColor: const Color(0xFF2E7D32),
                    iconColor: Colors.white,
                    size: 80,
                  ),
                ],
              ),
              const SizedBox(height: 130),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTimeRow(
    int value,
    String unit, {
    bool isActive = false,
    bool isSeconds = false,
  }) {
    final textColor = isActive
        ? (_isFinished ? Colors.orange : const Color(0xFF1B5E20))
        : Colors.grey[300];
    final double fontSize = isSeconds ? 90 : 70;

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          value.toString().padLeft(2, '0'),
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isSeconds ? FontWeight.w400 : FontWeight.w200,
            color: textColor,
            height: 0.9,
            letterSpacing: -2,
          ),
        ),
        const SizedBox(width: 10),
        Text(
          unit,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: isActive ? Colors.grey[600] : Colors.grey[300],
          ),
        ),
      ],
    );
  }

  Widget _buildCircleButton({
    required IconData icon,
    required VoidCallback onTap,
    required Color bgColor,
    required Color iconColor,
    double size = 60,
    bool hasBorder = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: bgColor,
          shape: BoxShape.circle,
          border: hasBorder ? Border.all(color: Colors.grey[300]!) : null,
          boxShadow: !hasBorder
              ? [
                  BoxShadow(
                    color: bgColor.withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ]
              : null,
        ),
        child: Icon(icon, color: iconColor, size: size * 0.4),
      ),
    );
  }
}
