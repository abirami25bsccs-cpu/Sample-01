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

  Map<String, dynamic> toJson() => {
        'id': id,
        'tankId': tankId,
        'timestamp': timestamp.toIso8601String(),
        'ph': ph,
        'ammoniaPpm': ammoniaPpm,
        'nitritePpm': nitritePpm,
        'nitratePpm': nitratePpm,
        'temperatureC': temperatureC,
        'notes': notes,
      };

  factory WaterReading.fromJson(Map<String, dynamic> json) {
    return WaterReading(
      id: json['id'] as String,
      tankId: json['tankId'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      ph: (json['ph'] as num).toDouble(),
      ammoniaPpm: (json['ammoniaPpm'] as num).toDouble(),
      nitritePpm: (json['nitritePpm'] as num).toDouble(),
      nitratePpm: (json['nitratePpm'] as num).toDouble(),
      temperatureC: (json['temperatureC'] as num).toDouble(),
      notes: json['notes'] as String?,
    );
  }
}
