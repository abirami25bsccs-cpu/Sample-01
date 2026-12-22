class WaterReading {
  const WaterReading({
    required this.id,
    required this.tankId,
    required this.timestamp,
    required this.ph,
    required this.ammoniaPpm,
    required this.nitritePpm,
    required this.nitratePpm,
    required this.temperatureC,
    this.notes,
  });

  final String id;
  final String tankId;
  final DateTime timestamp;
  final double ph;
  final double ammoniaPpm;
  final double nitritePpm;
  final double nitratePpm;
  final double temperatureC;
  final String? notes;
}
