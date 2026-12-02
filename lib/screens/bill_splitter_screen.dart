import 'package:flutter/material.dart';

class BillSplitterScreen extends StatefulWidget {
  const BillSplitterScreen({super.key});

  @override
  State<BillSplitterScreen> createState() => _BillSplitterScreenState();
}

class _BillSplitterScreenState extends State<BillSplitterScreen> {
  final TextEditingController _billCtrl = TextEditingController(text: '120.00');
  final TextEditingController _peopleCtrl = TextEditingController(text: '3');
  final TextEditingController _customShareCtrl = TextEditingController(text: '40');
  bool splitEvenly = true;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is double && args > 0) {
        _billCtrl.text = args.toStringAsFixed(2);
      }
      _initialized = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    double totalBill = double.tryParse(_billCtrl.text) ?? 0;
    int people = int.tryParse(_peopleCtrl.text) ?? 1;
    if (people < 1) people = 1;

    double evenShare = totalBill / people;
    double myPercent = (double.tryParse(_customShareCtrl.text) ?? 0).clamp(0, 100);
    double myCustomCost = totalBill * (myPercent / 100);
    double remainingCost = totalBill - myCustomCost;

    return Scaffold(
      appBar: AppBar(title: const Text('Bill Splitter')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _billCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Total Monthly Bill (\$)',
                border: OutlineInputBorder(),
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: const Text('Split Evenly'),
              subtitle: Text(splitEvenly
                  ? 'Divide equally among flatmates'
                  : 'Calculate by percentage of usage'),
              value: splitEvenly,
              onChanged: (val) => setState(() => splitEvenly = val),
            ),
            const SizedBox(height: 12),
            if (splitEvenly) ...[
              TextField(
                controller: _peopleCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Number of People',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text('Each Person Pays', style: TextStyle(fontSize: 16)),
                      const SizedBox(height: 8),
                      Text(
                        '\$${evenShare.toStringAsFixed(2)}',
                        style: const TextStyle(
                            fontSize: 32, fontWeight: FontWeight.bold, color: Colors.indigo),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              TextField(
                controller: _customShareCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Your Usage Share (%)',
                  border: OutlineInputBorder(),
                ),
                onChanged: (_) => setState(() {}),
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text('Your Share (${myPercent.toStringAsFixed(0)}%): \$${myCustomCost.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Text('Others Pay: \$${remainingCost.toStringAsFixed(2)}',
                          style: const TextStyle(fontSize: 16, color: Colors.grey)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
