import 'dart:async';
import 'package:flutter/material.dart';

class RestTimerSheet extends StatefulWidget {
  final int initialSeconds;
  final String reason;

  const RestTimerSheet({
    super.key,
    required this.initialSeconds,
    required this.reason,
  });

  @override
  State<RestTimerSheet> createState() => _RestTimerSheetState();
}

class _RestTimerSheetState extends State<RestTimerSheet> {
  late int _remaining;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _remaining = widget.initialSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_remaining <= 1) {
        t.cancel();
        if (mounted) setState(() => _remaining = 0);
      } else {
        if (mounted) setState(() => _remaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final m = (_remaining ~/ 60).toString().padLeft(2, '0');
    final s = (_remaining % 60).toString().padLeft(2, '0');
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF111827),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.reason,
              style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 13)),
          const SizedBox(height: 10),
          Text('$m:$s',
              style: const TextStyle(
                  fontSize: 52, fontWeight: FontWeight.w800, color: Colors.white)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton(
                onPressed: () => setState(() => _remaining += 30),
                child: const Text('+30s'),
              ),
              const SizedBox(width: 12),
              FilledButton(
                onPressed: () => Navigator.pop(context),
                child: Text(_remaining == 0 ? 'Done' : 'Skip'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
