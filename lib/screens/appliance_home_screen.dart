import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/appliance.dart';

class ApplianceHomeScreen extends StatefulWidget {
  const ApplianceHomeScreen({super.key});

  @override
  State<ApplianceHomeScreen> createState() => _ApplianceHomeScreenState();
}

class _ApplianceHomeScreenState extends State<ApplianceHomeScreen> {
  List<Appliance> appliances = [];
  double pricePerKwh = 0.25;

  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _wattsController = TextEditingController();
  final TextEditingController _hoursController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      pricePerKwh = prefs.getDouble('grid_price') ?? 0.25;
      _priceController.text = pricePerKwh.toString();

      final String? savedList = prefs.getString('appliances');
      if (savedList != null) {
        final List<dynamic> decoded = jsonDecode(savedList);
        appliances = decoded.map((item) => Appliance.fromMap(item)).toList();
      } else {
        appliances = [
          Appliance(name: 'Air Conditioner', watts: 1200, hoursPerDay: 6),
        ];
      }
      _sortAppliances();
    });
  }

  Future<void> _saveData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('grid_price', pricePerKwh);
    final String encoded =
        jsonEncode(appliances.map((a) => a.toMap()).toList());
    await prefs.setString('appliances', encoded);
  }

  void _sortAppliances() {
    appliances.sort((a, b) =>
        b.monthlyCost(pricePerKwh).compareTo(a.monthlyCost(pricePerKwh)));
  }

  void _addAppliance() {
    final String name = _nameController.text.trim();
    final double? watts = double.tryParse(_wattsController.text);
    final double? hours = double.tryParse(_hoursController.text);

    if (name.isEmpty || watts == null || hours == null || watts <= 0 || hours <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter valid name, watts, and hours.')),
      );
      return;
    }

    setState(() {
      appliances.add(Appliance(name: name, watts: watts, hoursPerDay: hours));
      _sortAppliances();
    });

    _saveData();
    _nameController.clear();
    _wattsController.clear();
    _hoursController.clear();
    Navigator.pop(context);
  }

  void _deleteAppliance(int index) {
    setState(() {
      appliances.removeAt(index);
    });
    _saveData();
  }

  double get totalMonthlyCost {
    double total = 0;
    for (var app in appliances) {
      total += app.monthlyCost(pricePerKwh);
    }
    return total;
  }

  double get totalMonthlyKwh {
    double total = 0;
    for (var app in appliances) {
      total += app.monthlyKwh;
    }
    return total;
  }

  void _showAddDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Appliance'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Appliance Name (e.g. Fridge)'),
            ),
            TextField(
              controller: _wattsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Power (Watts)'),
            ),
            TextField(
              controller: _hoursController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Hours used per day'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: _addAppliance,
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WattWise'),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.compare_arrows),
            tooltip: 'Grid vs Generator',
            onPressed: () => Navigator.pushNamed(
              context,
              '/compare',
              arguments: totalMonthlyKwh,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.people),
            tooltip: 'Bill Splitter',
            onPressed: () => Navigator.pushNamed(
              context,
              '/splitter',
              arguments: totalMonthlyCost,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.lightbulb_outline),
            tooltip: 'Saving Tips',
            onPressed: () => Navigator.pushNamed(
              context,
              '/tips',
              arguments: appliances,
            ),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Price per kWh (\$):',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ),
                        SizedBox(
                          width: 100,
                          child: TextField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                            onChanged: (val) {
                              final parsed = double.tryParse(val);
                              if (parsed != null && parsed >= 0) {
                                setState(() {
                                  pricePerKwh = parsed;
                                  _sortAppliances();
                                });
                                _saveData();
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total Usage: ${totalMonthlyKwh.toStringAsFixed(1)} kWh/mo'),
                        Text(
                          '\$${totalMonthlyCost.toStringAsFixed(2)} / mo',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.indigo,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Ranked Appliances (Highest to Lowest Cost)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: appliances.isEmpty
                  ? const Center(child: Text('No appliances added yet. Tap + to add one.'))
                  : ListView.builder(
                      itemCount: appliances.length,
                      itemBuilder: (context, index) {
                        final item = appliances[index];
                        return Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Colors.indigo.shade100,
                              child: Text('#${index + 1}'),
                            ),
                            title: Text(item.name,
                                style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(
                              '${item.watts.toInt()}W • ${item.hoursPerDay} hrs/day\n'
                              'Daily: \$${item.dailyCost(pricePerKwh).toStringAsFixed(2)} | '
                              '${item.monthlyKwh.toStringAsFixed(1)} kWh/mo',
                            ),
                            isThreeLine: true,
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  '\$${item.monthlyCost(pricePerKwh).toStringAsFixed(2)}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                    color: Colors.redAccent,
                                  ),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.grey),
                                  onPressed: () => _deleteAppliance(index),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Appliance'),
      ),
    );
  }
}
