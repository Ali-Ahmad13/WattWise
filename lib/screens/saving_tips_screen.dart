import 'package:flutter/material.dart';
import '../models/appliance.dart';

class SavingTipsScreen extends StatelessWidget {
  const SavingTipsScreen({super.key});

  String _getTipForAppliance(String name) {
    final lower = name.toLowerCase();
    if (lower.contains('ac') || lower.contains('air') || lower.contains('conditioner')) {
      return 'Set your AC to 24°C instead of 19°C and clean the filters monthly to cut cooling costs by up to 20%.';
    } else if (lower.contains('heater') || lower.contains('boiler')) {
      return 'Turn on the water heater 30 minutes before showering instead of leaving it running all day.';
    } else if (lower.contains('fridge') || lower.contains('refrigerator')) {
      return 'Keep the fridge door closed tightly and leave space behind it for airflow so the compressor works less.';
    } else if (lower.contains('wash') || lower.contains('dryer')) {
      return 'Wash clothes with cold water and air-dry during warm weather instead of using heat cycles.';
    } else if (lower.contains('tv') || lower.contains('pc') || lower.contains('computer')) {
      return 'Turn off power strips at night to avoid standby "vampire" power drain.';
    }
    return 'Reduce daily runtime by 1 hour or unplug this device when not actively in use.';
  }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)?.settings.arguments;
    final List<Appliance> appliances = args is List<Appliance> ? args : [];

    final topAppliances = appliances.take(3).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Smart Saving Tips')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: topAppliances.isEmpty
            ? const Center(
                child: Text('Add appliances on the home screen to see personalized saving tips!'),
              )
            : ListView.builder(
                itemCount: topAppliances.length,
                itemBuilder: (context, index) {
                  final app = topAppliances[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      leading: const Icon(Icons.tips_and_updates, color: Colors.amber, size: 32),
                      title: Text(
                        'Top #${index + 1}: ${app.name} (${app.watts.toInt()}W)',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6.0),
                        child: Text(_getTipForAppliance(app.name)),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}
