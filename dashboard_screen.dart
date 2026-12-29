import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../widgets/activity_rings.dart';
import '../widgets/macro_bar.dart';

class DashboardScreen extends StatelessWidget {
  final AppState state;
  const DashboardScreen({super.key, required this.state});

  @override
  Widget build(BuildContext context) {
    final targetKcal = state.profile.dailyCalorieTarget;
    final kcalProgress = targetKcal > 0 ? state.todayKcal / targetKcal : 0.0;
    final stepProgress = state.profile.stepGoal > 0 ? state.stepsToday / state.profile.stepGoal : 0.0;
    final activeProgress = state.activeMinutes / 60.0;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Vanakkam, ${state.profile.name}!',
                  style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: Colors.white),
                ),
                Text(
                  'HaxHealth × Apex Rep v5.0 • ${state.allFoods.length} Foods',
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: const Color(0xFF1F2937),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${state.prs.length} PRs',
                style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.w700, fontSize: 12),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            children: [
              ActivityRings(
                stepsProgress: stepProgress,
                kcalProgress: kcalProgress,
                activeMinProgress: activeProgress,
                steps: state.stepsToday,
                stepGoal: state.profile.stepGoal,
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _MiniStat(const Color(0xFF00E676), 'Distance', '${state.todayDistanceKm.toStringAsFixed(2)} km'),
                  _MiniStat(const Color(0xFF38BDF8), 'Eaten Kcal', '${state.todayKcal.round()}/$targetKcal'),
                  _MiniStat(const Color(0xFFA855F7), 'Active Min', '${state.activeMinutes}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white10),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Daily Macros / ஊட்டச்சத்து',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Colors.white)),
              const SizedBox(height: 10),
              MacroBar(label: 'Protein', value: state.todayProtein, target: state.profile.proteinTargetG.toDouble(), color: const Color(0xFF00E676)),
              const SizedBox(height: 8),
              MacroBar(label: 'Carbs', value: state.todayCarbs, target: state.profile.carbsTargetG.toDouble(), color: const Color(0xFF38BDF8)),
              const SizedBox(height: 8),
              MacroBar(label: 'Fat', value: state.todayFat, target: state.profile.fatTargetG.toDouble(), color: const Color(0xFFF59E0B)),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Water Intake / தண்ணீர்', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.white)),
                  Text('${state.waterMlToday} ml / ${state.profile.waterGoalMl} ml',
                      style: const TextStyle(color: Color(0xFF38BDF8), fontSize: 15)),
                ],
              ),
              Row(
                children: [
                  FilledButton.tonal(onPressed: () => state.addWater(250), child: const Text('+250ml')),
                  const SizedBox(width: 8),
                  FilledButton(onPressed: () => state.addWater(500), child: const Text('+500ml')),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MiniStat extends StatelessWidget {
  final Color color;
  final String label;
  final String value;
  const _MiniStat(this.color, this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(value, style: TextStyle(color: color, fontWeight: FontWeight.w800, fontSize: 15)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
      ],
    );
  }
}
