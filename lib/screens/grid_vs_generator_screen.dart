import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GridVsGeneratorScreen extends StatefulWidget {
  const GridVsGeneratorScreen({super.key});

  @override
  State<GridVsGeneratorScreen> createState() => _GridVsGeneratorScreenState();
}

class _GridVsGeneratorScreenState extends State<GridVsGeneratorScreen> {
  final TextEditingController _gridPriceCtrl = TextEditingController(text: '0.15');
  final TextEditingController _genPriceCtrl = TextEditingController(text: '0.45');
  final TextEditingController _kwhCtrl = TextEditingController(text: '216');
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is double && args > 0) {
        _kwhCtrl.text = args.toStringAsFixed(1);
      }
      _loadSavedPrices();
      _initialized = true;
    }
  }

  Future<void> _loadSavedPrices() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _gridPriceCtrl.text = (prefs.getDouble('grid_price') ?? 0.15).toString();
      _genPriceCtrl.text = (prefs.getDouble('gen_price') ?? 0.45).toString();
    });
  }

  Future<void> _saveGeneratorPrice(double val) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('gen_price', val);
  }

  @override
  Widget build(BuildContext context) {
    double kwh = double.tryParse(_kwhCtrl.text) ?? 0;
    double gridRate = double.tryParse(_gridPriceCtrl.text) ?? 0;
    double genRate = double.tryParse(_genPriceCtrl.text) ?? 0;

    double gridTotal = kwh * gridRate;
    double genTotal = kwh * genRate;
    double difference = (genTotal - gridTotal).abs();
    String cheaper = gridTotal < genTotal ? 'Main Grid' : 'Generator';

    return Scaffold(
      appBar: AppBar(title: const Text('Grid vs Generator')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _kwhCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Monthly Usage (kWh)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _gridPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Grid Price (\$/kWh)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _genPriceCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Generator (\$/kWh)',
                      border: OutlineInputBorder(),
                    ),
                    onChanged: (val) {
                      final parsed = double.tryParse(val);
                      if (parsed != null) _saveGeneratorPrice(parsed);
                      setState(() {});
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: Card(
                    color: Colors.blue.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.electrical_services, size: 36, color: Colors.blue),
                          const SizedBox(height: 8),
                          const Text('Main Grid', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text('\$${gridTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const Text('per month'),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Card(
                    color: Colors.orange.shade50,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          const Icon(Icons.bolt, size: 36, color: Colors.orange),
                          const SizedBox(height: 8),
                          const Text('Generator', style: TextStyle(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text('\$${genTotal.toStringAsFixed(2)}',
                              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                          const Text('per month'),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Card(
              color: Colors.green.shade50,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  gridTotal == genTotal
                      ? 'Both power sources cost the exact same.'
                      : '$cheaper is cheaper by \$${difference.toStringAsFixed(2)} per month.',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
