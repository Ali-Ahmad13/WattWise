class Appliance {
  String name;
  double watts;
  double hoursPerDay;

  Appliance({
    required this.name,
    required this.watts,
    required this.hoursPerDay,
  });

  // Formula: (watts * hours) / 1000
  double get dailyKwh => (watts * hoursPerDay) / 1000;
  double get monthlyKwh => dailyKwh * 30;

  double dailyCost(double pricePerKwh) => dailyKwh * pricePerKwh;
  double monthlyCost(double pricePerKwh) => monthlyKwh * pricePerKwh;

  // Convert to/from Map for shared_preferences storage
  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'watts': watts,
      'hoursPerDay': hoursPerDay,
    };
  }

  factory Appliance.fromMap(Map<String, dynamic> map) {
    return Appliance(
      name: map['name'],
      watts: (map['watts'] as num).toDouble(),
      hoursPerDay: (map['hoursPerDay'] as num).toDouble(),
    );
  }
}
