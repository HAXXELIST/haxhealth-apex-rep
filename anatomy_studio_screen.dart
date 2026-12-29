import 'package:flutter/material.dart';
import '../models/exercise.dart';
import '../state/app_state.dart';
import '../widgets/youtube_embed_player.dart';
import '../widgets/rest_timer_sheet.dart';

class AnatomyStudioScreen extends StatefulWidget {
  final AppState state;
  const AnatomyStudioScreen({super.key, required this.state});

  @override
  State<AnatomyStudioScreen> createState() => _AnatomyStudioScreenState();
}

class _AnatomyStudioScreenState extends State<AnatomyStudioScreen> {
  bool _isFront = true;
  bool _matchAll = false;
  final Set<String> _selected = {'Chest', 'Arms'};

  static const _frontMuscles = [
    'Traps', 'Shoulders', 'Chest', 'Biceps', 'Forearms', 'Abs', 'Obliques', 'Quads', 'Adductors', 'Calves'
  ];
  static const _backMuscles = [
    'Traps', 'Back', 'Mid Back', 'Lower Back', 'Lats', 'Triceps', 'Glutes', 'Hamstrings', 'Calves'
  ];

  void _toggle(String m) {
    setState(() {
      if (_selected.contains(m)) {
        _selected.remove(m);
      } else {
        _selected.add(m);
      }
    });
  }

  void _openVideoModal(Exercise ex) {
    final setsCtrl = TextEditingController(text: '3');
    final repsCtrl = TextEditingController(text: '10');
    final weightCtrl = TextEditingController(text: '10');
    int rpe = 8;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF0F172A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheet) {
          final sets = int.tryParse(setsCtrl.text) ?? 3;
          final reps = int.tryParse(repsCtrl.text) ?? 10;
          final weight = double.tryParse(weightCtrl.text) ?? 0;
          final oneRm = WorkoutLog.calculateEpley1RM(weight, reps);

          return SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(18, 18, 18, MediaQuery.of(ctx).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(ex.name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
                Text('${ex.allMuscles.join(' + ')} • ${ex.source}',
                    style: const TextStyle(fontSize: 11, color: Color(0xFF38BDF8))),
                const SizedBox(height: 12),
                if (ex.youtubeId != null && ex.youtubeId!.isNotEmpty) ...[
                  YoutubeEmbedPlayer(videoId: ex.youtubeId!, title: ex.name),
                  const SizedBox(height: 10),
                ],
                ...ex.steps.map((s) => Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text('• $s', style: const TextStyle(fontSize: 12, color: Colors.white70)),
                    )),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: setsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Sets'),
                        onChanged: (_) => setSheet(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: repsCtrl,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Reps'),
                        onChanged: (_) => setSheet(() {}),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: weightCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: const InputDecoration(labelText: 'Weight kg'),
                        onChanged: (_) => setSheet(() {}),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text('RPE: $rpe/10 • Epley 1RM: ${oneRm.toStringAsFixed(1)} kg',
                    style: const TextStyle(color: Color(0xFF00E676), fontWeight: FontWeight.w700)),
                Slider(
                  value: rpe.toDouble(),
                  min: 1,
                  max: 10,
                  divisions: 9,
                  onChanged: (v) => setSheet(() => rpe = v.round()),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () async {
                      final isPr = await widget.state.logWorkout(
                        exercise: ex,
                        sets: sets,
                        reps: reps,
                        weightKg: weight,
                        rpe: rpe,
                      );
                      if (ctx.mounted) Navigator.pop(ctx);
                      if (!mounted) return;
                      if (isPr) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: const Color(0xFF00E676),
                            content: Text('NEW PR! ${ex.name} — ${oneRm.toStringAsFixed(1)} kg',
                                style: const TextStyle(color: Colors.black)),
                          ),
                        );
                      }
                      showModalBottomSheet(
                        context: context,
                        backgroundColor: Colors.transparent,
                        builder: (_) => RestTimerSheet(
                          initialSeconds: rpe >= 9 ? 150 : 90,
                          reason: rpe >= 9 ? 'RPE $rpe • Extended 2m 30s rest' : 'Standard 90s rest',
                        ),
                      );
                    },
                    child: const Text('Log Set & Start Rest Timer'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final muscles = _isFront ? _frontMuscles : _backMuscles;
    final matching = widget.state.allExercises.where((ex) {
      return _matchAll ? ex.matchesAll(_selected) : ex.matchesAny(_selected);
    }).toList();
    matching.sort((a, b) => (a.youtubeId != null ? 0 : 1).compareTo(b.youtubeId != null ? 0 : 1));

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset('assets/images/app_logo.png', width: 34, height: 34),
                ),
                const SizedBox(width: 8),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('3D Front & Back Studio',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Colors.white)),
                    Text("Multi-muscle Fit'distance videos",
                        style: TextStyle(fontSize: 10, color: Colors.white54)),
                  ],
                ),
              ],
            ),
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Front')),
                ButtonSegment(value: false, label: Text('Back 3D')),
              ],
              selected: {_isFront},
              onSelectionChanged: (s) => setState(() => _isFront = s.first),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            color: const Color(0xFF0B0F19),
            height: 310,
            child: Image.asset(
              _isFront ? 'assets/images/anatomy_front.jpg' : 'assets/images/anatomy_back.jpg',
              fit: BoxFit.contain,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: muscles.map((m) {
            return FilterChip(
              label: Text(m, style: const TextStyle(fontSize: 11)),
              selected: _selected.contains(m),
              onSelected: (_) => _toggle(m),
            );
          }).toList(),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${matching.length} workouts', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            TextButton(
              onPressed: () => setState(() => _matchAll = !_matchAll),
              child: Text(_matchAll ? 'Match: ALL (AND)' : 'Match: ANY (OR)'),
            ),
          ],
        ),
        ...matching.map(
          (ex) => Card(
            color: const Color(0xFF111827),
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Icon(
                ex.youtubeId != null ? Icons.play_circle_fill_rounded : Icons.fitness_center_rounded,
                color: ex.youtubeId != null ? const Color(0xFFEF4444) : Colors.white54,
                size: 32,
              ),
              title: Text(ex.name, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: 14)),
              subtitle: Text('${ex.allMuscles.join(' • ')} | ${ex.equip}',
                  style: const TextStyle(color: Colors.white60, fontSize: 11)),
              trailing: FilledButton.tonal(
                onPressed: () => _openVideoModal(ex),
                child: Text(ex.youtubeId != null ? 'Watch' : 'Log'),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
