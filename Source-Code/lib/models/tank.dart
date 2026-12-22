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

  Tank copyWith({
    String? id,
    String? name,
    double? volumeLiters,
    WaterType? waterType,
    double? minPh,
    double? maxPh,
    double? minTempC,
    double? maxTempC,
  }) {
    return Tank(
      id: id ?? this.id,
      name: name ?? this.name,
      volumeLiters: volumeLiters ?? this.volumeLiters,
      waterType: waterType ?? this.waterType,
      minPh: minPh ?? this.minPh,
      maxPh: maxPh ?? this.maxPh,
      minTempC: minTempC ?? this.minTempC,
      maxTempC: maxTempC ?? this.maxTempC,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'volumeLiters': volumeLiters,
        'waterType': waterType.name,
        'minPh': minPh,
        'maxPh': maxPh,
        'minTempC': minTempC,
        'maxTempC': maxTempC,
      };

  factory Tank.fromJson(Map<String, dynamic> json) {
    return Tank(
      id: json['id'] as String,
      name: json['name'] as String,
      volumeLiters: (json['volumeLiters'] as num).toDouble(),
      waterType: WaterType.values.firstWhere(
        (e) => e.name == json['waterType'],
        orElse: () => WaterType.freshwater,
      ),
      minPh: (json['minPh'] as num).toDouble(),
      maxPh: (json['maxPh'] as num).toDouble(),
      minTempC: (json['minTempC'] as num).toDouble(),
      maxTempC: (json['maxTempC'] as num).toDouble(),
    );
  }
}
