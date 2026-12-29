import 'dart:async';
import 'package:pedometer/pedometer.dart';

class StepService {
  StreamSubscription<StepCount>? _sub;
  int? _baseline;
  int _offset = 0;

  void startListening({
    required int currentStoredSteps,
    required void Function(int steps) onStepsUpdated,
    void Function(String error)? onError,
  }) {
    _offset = currentStoredSteps;
    _sub?.cancel();
    try {
      _sub = Pedometer.stepCountStream.listen(
        (event) {
          _baseline ??= event.steps;
          onStepsUpdated(_offset + (event.steps - _baseline!).clamp(0, 100000));
        },
        onError: (Object e) {
          if (onError != null) onError(e.toString());
        },
        cancelOnError: false,
      );
    } catch (e) {
      if (onError != null) onError(e.toString());
    }
  }

  void dispose() {
    _sub?.cancel();
    _sub = null;
  }
}
