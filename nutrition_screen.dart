import 'package:flutter/material.dart';
import '../models/food_item.dart';
import '../services/nutrition_api_service.dart';
import '../state/app_state.dart';

class NutritionScreen extends StatefulWidget {
  final AppState state;
  const NutritionScreen({super.key, required this.state});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  String _query = '';
  String _mode = 'local'; // local, usda, off
  bool _loading = false;
  String? _error;
  List<FoodItem> _remote = [];

  Future<void> _searchRemote() async {
    if (_mode == 'local' || _query.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final res = _mode == 'usda'
          ? await NutritionApiService.searchUsda(
              _query,
              apiKey: widget.state.profile.usdaApiKey,
            )
          : await NutritionApiService.searchOpenFoodFacts(_query);
      if (mounted) setState(() => _remote = res);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final items = _mode == 'local'
        ? widget.state.allFoods
            .where((f) =>
                q.isEmpty ||
                f.name.toLowerCase().contains(q) ||
                f.tamilName.toLowerCase().contains(q))
            .take(60)
            .toList()
        : _remote;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: _mode == 'local'
                        ? 'Search 1,190 Tamil/Indian foods...'
                        : 'Search 400,000+ verified foods (press Go)...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: const Color(0xFF111827),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: (v) => setState(() => _query = v),
                  onSubmitted: (_) => _searchRemote(),
                ),
              ),
              if (_mode != 'local') ...[
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _loading ? null : _searchRemote,
                  child: const Text('Go'),
                ),
              ],
            ],
          ),
        ),
        Wrap(
          spacing: 6,
          children: [
            ChoiceChip(
              label: const Text('Local India (1,190)', style: TextStyle(fontSize: 11)),
              selected: _mode == 'local',
              onSelected: (_) => setState(() => _mode = 'local'),
            ),
            ChoiceChip(
              label: const Text('USDA FDC (CC0)', style: TextStyle(fontSize: 11)),
              selected: _mode == 'usda',
              onSelected: (_) => setState(() => _mode = 'usda'),
            ),
            ChoiceChip(
              label: const Text('Open Food Facts', style: TextStyle(fontSize: 11)),
              selected: _mode == 'off',
              onSelected: (_) => setState(() => _mode = 'off'),
            ),
          ],
        ),
        if (_loading) const Padding(padding: EdgeInsets.all(14), child: CircularProgressIndicator()),
        if (_error != null) Text(_error!, style: const TextStyle(color: Colors.redAccent)),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: items.length,
            itemBuilder: (_, i) {
              final f = items[i];
              return Card(
                color: const Color(0xFF111827),
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(f.name,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                  subtitle: Text(
                    '${f.tamilName} • ${f.kcalPer100g.round()} kcal/100g • P ${f.proteinPer100g}g',
                    style: const TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.add_circle, color: Color(0xFF00E676)),
                    onPressed: () {
                      widget.state.logMeal(f, 'lunch', 100);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Logged 100g ${f.name}!')),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
