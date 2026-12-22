enum Temperament { peaceful, semiAggressive, aggressive }

extension TemperamentLabel on Temperament {
  String get label => switch (this) {
        Temperament.peaceful => 'Peaceful',
        Temperament.semiAggressive => 'Semi-aggressive',
        Temperament.aggressive => 'Aggressive',
      };
}

class FishSpecies {
  const FishSpecies({
    required this.id,
    required this.commonName,
    required this.scientificName,
    required this.minPh,
    required this.maxPh,
    required this.minTempC,
    required this.maxTempC,
    required this.minTankLiters,
    required this.temperament,
    required this.finNipper,
    this.incompatibleTags = const <String>[],
  });

  final String id;
  final String commonName;
  final String scientificName;
  final double minPh;
  final double maxPh;
  final double minTempC;
  final double maxTempC;
  final double minTankLiters;
  final Temperament temperament;
  final bool finNipper;
  final List<String> incompatibleTags;
}
