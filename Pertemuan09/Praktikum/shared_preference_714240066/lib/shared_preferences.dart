import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SharedPreferencesPage extends StatefulWidget {
  const SharedPreferencesPage({super.key});

  @override
  State<SharedPreferencesPage> createState() => _SharedPreferencesPageState();
}

class _SharedPreferencesPageState extends State<SharedPreferencesPage> {
  static const String _dataKey = 'custom_value';

  final _inputController = TextEditingController();
  final _resultController = TextEditingController();

  Future<void> _saveValue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dataKey, _inputController.text);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nilai berhasil disimpan')),
    );
  }

  Future<void> _getValue() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_dataKey);

    setState(() {
      _resultController.text = value ?? 'null';
    });
  }

  Future<void> _deleteValue() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_dataKey);

    setState(() {
      _resultController.clear();
    });

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Nilai berhasil dihapus')),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    _resultController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Shared Preferences')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _inputController,
              decoration: const InputDecoration(
                labelText: 'Masukkan Nilai',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _resultController,
              readOnly: true,
              decoration: const InputDecoration(
                labelText: 'Hasil Get Value',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton(
                  onPressed: _saveValue,
                  child: const Text('Save'),
                ),
                ElevatedButton(
                  onPressed: _getValue,
                  child: const Text('Get Value'),
                ),
                OutlinedButton(
                  onPressed: _deleteValue,
                  child: const Text('Delete Value'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}