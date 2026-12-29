import 'dart:async';
import 'package:flutter/material.dart';
import '../state/app_state.dart';

class DistanceScreen extends StatefulWidget {
  final AppState state;
  const DistanceScreen({super.key, required this.state});

  @override
  State<DistanceScreen> createState() => _DistanceScreenState();
}

class _DistanceScreenState extends State<DistanceScreen> {
  Timer? _timer;
  bool _running = false;
  int _elapsedSeconds = 0;
  int _startSteps = 0;

  void _toggleTimer() {
    if (_running) {
      _timer?.cancel();
      setState(() => _running = false);
    } else {
      _startSteps = widget.state.stepsToday;
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() => _elapsedSeconds++);
      });
      setState(() => _running = true);
    }
  }

  void _reset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _elapsedSeconds = 0;
      _startSteps = widget.state.stepsToday;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sessionSteps = (widget.state.stepsToday - _startSteps).clamp(0, 100000);
    final sessionMeters = sessionSteps * widget.state.profile.strideMeters;
    final sessionKm = sessionMeters / 1000.0;
    final paceMinPerKm =
        sessionKm > 0.05 ? (_elapsedSeconds / 60.0) / sessionKm : 0.0;
    final min = (_elapsedSeconds ~/ 60).toString().padLeft(2, '0');
    final sec = (_elapsedSeconds % 60).toString().padLeft(2, '0');

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'FitDistance • 400m Lap & Step Tracker',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white),
        ),
        Text(
          'Stride length: ${widget.state.profile.strideMeters.toStringAsFixed(2)}m (from ${widget.state.profile.heightCm.round()}cm height)',
          style: const TextStyle(fontSize: 12, color: Colors.white54),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              Text(
                '${widget.state.todayDistanceKm.toStringAsFixed(2)} km',
                style: const TextStyle(
                    fontSize: 42, fontWeight: FontWeight.w800, color: Color(0xFF00E676)),
              ),
              Text(
                '${widget.state.stepsToday} steps today  •  ${widget.state.completed400mLaps} × 400m laps',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _Stat('Session Time', '$min:$sec'),
                  _Stat('Session Dist', '${sessionMeters.round()} m'),
                  _Stat('Pace',
                      paceMinPerKm > 0 ? '${paceMinPerKm.toStringAsFixed(1)} m/km' : '--'),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  FilledButton.icon(
                    icon: Icon(_running ? Icons.pause : Icons.play_arrow),
                    label: Text(_running ? 'Pause' : 'Start Run/Walk'),
                    onPressed: _toggleTimer,
                  ),
                  const SizedBox(width: 10),
                  OutlinedButton(onPressed: _reset, child: const Text('Reset')),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  ActionChip(
                    label: const Text('+545 steps (400m)'),
                    onPressed: () => widget.state.addManualSteps(545),
                  ),
                  ActionChip(
                    label: const Text('+1000 steps'),
                    onPressed: () => widget.state.addManualSteps(1000),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  final String label;
  final String value;
  const _Stat(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF38BDF8))),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white54)),
      ],
    );
  }
}
