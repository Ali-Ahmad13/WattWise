import 'package:flutter/material.dart';
import 'screens/appliance_home_screen.dart';
import 'screens/grid_vs_generator_screen.dart';
import 'screens/bill_splitter_screen.dart';
import 'screens/saving_tips_screen.dart';

void main() {
  runApp(const WattWiseApp());
}

class WattWiseApp extends StatelessWidget {
  const WattWiseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WattWise',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const ApplianceHomeScreen(),
        '/compare': (context) => const GridVsGeneratorScreen(),
        '/splitter': (context) => const BillSplitterScreen(),
        '/tips': (context) => const SavingTipsScreen(),
      },
    );
  }
}
