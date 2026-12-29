import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../state/app_state.dart';

class ProfileScreen extends StatefulWidget {
  final AppState state;
  const ProfileScreen({super.key, required this.state});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  late TextEditingController _nameCtrl;
  late TextEditingController _weightCtrl;
  late TextEditingController _heightCtrl;
  late TextEditingController _usdaCtrl;

  @override
  void initState() {
    super.initState();
    final p = widget.state.profile;
    _nameCtrl = TextEditingController(text: p.name);
    _weightCtrl = TextEditingController(text: p.weightKg.toString());
    _heightCtrl = TextEditingController(text: p.heightCm.toString());
    _usdaCtrl = TextEditingController(text: p.usdaApiKey);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _weightCtrl.dispose();
    _heightCtrl.dispose();
    _usdaCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.state.profile;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Profile & API Keys',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Colors.white)),
        const SizedBox(height: 12),
        TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Name')),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _weightCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Weight (kg)'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: TextField(
                controller: _heightCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Height (cm)'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        TextField(
          controller: _usdaCtrl,
          decoration: const InputDecoration(
            labelText: 'USDA FDC API Key (free from api.data.gov)',
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: () async {
            final u = p.copyWith(
              name: _nameCtrl.text.trim().isEmpty ? 'Haxxel' : _nameCtrl.text.trim(),
              weightKg: double.tryParse(_weightCtrl.text) ?? p.weightKg,
              heightCm: double.tryParse(_heightCtrl.text) ?? p.heightCm,
              usdaApiKey: _usdaCtrl.text.trim().isEmpty ? 'DEMO_KEY' : _usdaCtrl.text.trim(),
            );
            await widget.state.updateProfile(u);
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Saved! Daily target: ${u.dailyCalorieTarget} kcal')),
            );
          },
          child: const Text('Save Profile'),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          icon: const Icon(Icons.copy),
          label: const Text('Copy JSON Backup'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: widget.state.exportBackupJson()));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Backup copied!')),
            );
          },
        ),
      ],
    );
  }
}
