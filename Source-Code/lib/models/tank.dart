enum WaterType { freshwater, saltwater }

class Tank {
  const Tank({
    required this.id,
    required this.name,
    required this.volumeLiters,
    required this.waterType,
    required this.minPh,
    required this.maxPh,
    required this.minTempC,
    required this.maxTempC,
  });

  final String id;
  final String name;
  final double volumeLiters;
  final WaterType waterType;
  final double minPh;
  final double maxPh;
  final double minTempC;
  final double maxTempC;
}
