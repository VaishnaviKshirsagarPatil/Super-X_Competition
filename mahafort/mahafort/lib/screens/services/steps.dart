import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lottie/lottie.dart';
import 'package:pedometer/pedometer.dart';
import 'package:permission_handler/permission_handler.dart';

class RealTimeStepCounter extends StatefulWidget {
  const RealTimeStepCounter({super.key});

  @override
  State<RealTimeStepCounter> createState() => _RealTimeStepCounterState();
}

class _RealTimeStepCounterState extends State<RealTimeStepCounter>
    with SingleTickerProviderStateMixin {
  StreamSubscription<StepCount>? _stepSubscription;
  StreamSubscription<PedestrianStatus>? _statusSubscription;
  late Stream<StepCount> _stepCountStream;
  late Stream<PedestrianStatus> _pedestrianStatusStream;

  int _totalSteps = 0;
  int _initialSteps = 0;
  int _currentSteps = 0;
  bool _isRunning = false;
  bool _isPaused = false;
  String _status = 'Stopped';
  double _glow = 0.0;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _requestPermission();
    _initPedometer();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _animationController.addListener(() {
      setState(() => _glow = 8 + 8 * _animationController.value);
    });
  }

  Future<void> _requestPermission() async {
    if (await Permission.activityRecognition.isDenied) {
      await Permission.activityRecognition.request();
    }
  }

  void _initPedometer() {
    _pedestrianStatusStream = Pedometer.pedestrianStatusStream;
    _stepCountStream = Pedometer.stepCountStream;
    _statusSubscription =
        _pedestrianStatusStream.listen(_onPedestrianStatusChanged);
  }

  void _onPedestrianStatusChanged(PedestrianStatus event) {
    setState(() => _status = event.status.toUpperCase());
  }

  void _onStepCount(StepCount event) {
    setState(() {
      _totalSteps = event.steps;
      if (_initialSteps == 0) _initialSteps = event.steps;
      _currentSteps = _totalSteps - _initialSteps;
      if (_currentSteps < 0) _currentSteps = 0;
    });
  }

  void _toggleStartStop() {
    if (!_isRunning) {
      // Start tracking
      _stepSubscription = _stepCountStream.listen(_onStepCount);
      setState(() {
        _isRunning = true;
        _isPaused = false;
      });
    } else {
      // Stop tracking
      _stepSubscription?.cancel();
      setState(() {
        _isRunning = false;
        _isPaused = false;
        _currentSteps = 0;
        _initialSteps = 0;
        _totalSteps = 0;
        _status = 'Stopped';
      });
    }
  }

  void _togglePause() {
    if (_isRunning && !_isPaused) {
      _stepSubscription?.pause();
      setState(() => _isPaused = true);
    } else if (_isPaused) {
      _stepSubscription?.resume();
      setState(() => _isPaused = false);
    }
  }

  @override
  void dispose() {
    _stepSubscription?.cancel();
    _statusSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final steps = _currentSteps;
    final distance = (steps * 0.762 / 1000).toStringAsFixed(2);
    final calories = (steps * 0.04).toStringAsFixed(0);
    final time = (steps * 0.01).toStringAsFixed(0);

    final circleSize = size.width * 0.6;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF3E9),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 248, 116, 67),
        centerTitle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(25)),
        ),
      
        title: Text(
          'Step Tracker',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w600,
            color: Colors.black,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: _isRunning
                    ? (_status.contains('WALK')
                        ? Colors.green
                        : Colors.orangeAccent)
                    : Colors.grey,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                _isRunning
                    ? (_isPaused ? "PAUSED" : _status)
                    : 'STOPPED',
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 15),
              ),
            ),
            const SizedBox(height: 15),
        
            AnimatedContainer(
              duration: const Duration(milliseconds: 600),
              width: circleSize,
              height: circleSize,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: _isRunning
                      ? [Colors.deepOrange, Colors.orangeAccent]
                      : [Colors.grey.shade400, Colors.grey.shade300],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                boxShadow: [
                  BoxShadow(
                      color: _isRunning
                          ? Colors.deepOrange.withOpacity(0.5)
                          : Colors.grey.withOpacity(0.3),
                      blurRadius: _glow,
                      offset: const Offset(0, 8))
                ],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder:
                      (child, animation) => ScaleTransition(scale: animation, child: child),
                  child: Text(
                    '$steps',
                    key: ValueKey<int>(steps),
                    style: GoogleFonts.poppins(
                      fontSize: size.width * 0.13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        
            const SizedBox(height: 8),
            Text(
              "STEPS",
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                letterSpacing: 1.5,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 20),
        
            _buildStatCard('Distance', '$distance km', Icons.map, Colors.purple),
            const SizedBox(height: 12),
            _buildStatCard('Calories', '$calories kcal',
                Icons.local_fire_department, Colors.red),
            const SizedBox(height: 12),
            _buildStatCard('Active Time', '$time min', Icons.timer, Colors.teal),
        
            const SizedBox(height: 20),
        
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: [
                // 🟢 Combined START / STOP button
                _buildAnimatedButton(
                  text: _isRunning ? "STOP" : "START",
                  icon: _isRunning ? Icons.stop : Icons.play_arrow,
                  color1: _isRunning ? Colors.redAccent : Colors.greenAccent,
                  color2: _isRunning ? Colors.red : Colors.green,
                  onTap: _toggleStartStop,
                ),
        
                // 🟠 Pause / Resume button (unchanged)
                _buildAnimatedButton(
                    text: _isPaused ? "RESUME" : "PAUSE",
                    icon: _isPaused ? Icons.play_circle : Icons.pause,
                    color1: Colors.orangeAccent,
                    color2: Colors.deepOrange,
                    onTap: _togglePause),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
              color: Colors.black12, blurRadius: 10, offset: const Offset(0, 5))
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black54)),
              const SizedBox(height: 3),
              Text(value,
                  style: GoogleFonts.poppins(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Colors.black87)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedButton({
    required String text,
    required IconData icon,
    required Color color1,
    required Color color2,
    required VoidCallback onTap,
  }) {
    final width = MediaQuery.of(context).size.width * 0.40;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 5),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [color1, color2],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: color2.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 26),
            const SizedBox(height: 4),
            Text(
              text,
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
