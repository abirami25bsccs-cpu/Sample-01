import 'package:aquapet/models/fish_species.dart';
import 'package:aquapet/services/compatibility_checker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const checker = CompatibilityChecker();

  const neon = FishSpecies(
    id: 'neon_tetra',
    commonName: 'Neon Tetra',
    scientificName: 'Paracheirodon innesi',
    minPh: 6.0,
    maxPh: 7.0,
    minTempC: 22,
    maxTempC: 26,
    minTankLiters: 40,
    temperament: Temperament.peaceful,
    finNipper: false,
  );

  const cory = FishSpecies(
    id: 'corydoras',
    commonName: 'Corydoras',
    scientificName: 'Corydoras aeneus',
    minPh: 6.0,
    maxPh: 8.0,
    minTempC: 22,
    maxTempC: 26,
    minTankLiters: 60,
    temperament: Temperament.peaceful,
    finNipper: false,
  );

  const betta = FishSpecies(
    id: 'betta',
    commonName: 'Betta',
    scientificName: 'Betta splendens',
    minPh: 6.5,
    maxPh: 7.5,
    minTempC: 24,
    maxTempC: 28,
    minTankLiters: 20,
    temperament: Temperament.aggressive,
    finNipper: true,
    incompatibleTags: ['long_fin', 'betta', 'similar_betta'],
  );

  const guppy = FishSpecies(
    id: 'guppy',
    commonName: 'Guppy',
    scientificName: 'Poecilia reticulata',
    minPh: 6.8,
    maxPh: 7.8,
    minTempC: 22,
    maxTempC: 28,
    minTankLiters: 40,
    temperament: Temperament.peaceful,
    finNipper: false,
    incompatibleTags: ['fin_nipper_target'],
  );

  const goldfish = FishSpecies(
    id: 'goldfish',
    commonName: 'Goldfish',
    scientificName: 'Carassius auratus',
    minPh: 7.0,
    maxPh: 8.4,
    minTempC: 18,
    maxTempC: 22,
    minTankLiters: 75,
    temperament: Temperament.peaceful,
    finNipper: false,
  );

  test('compatible peaceful species are safe in adequate tank', () {
    final report = checker.evaluate([neon, cory], 100);
    expect(report.verdict, CompatibilityVerdict.safe);
    expect(report.phOverlap, isNotNull);
  });

  test('aggressive and peaceful mix is incompatible', () {
    final report = checker.evaluate([betta, guppy], 80);
    expect(report.verdict, CompatibilityVerdict.incompatible);
    expect(report.issues.any((i) => i.message.toLowerCase().contains('aggressive')), isTrue);
  });

  test('no temperature overlap is incompatible', () {
    final report = checker.evaluate([goldfish, betta], 120);
    expect(report.verdict, CompatibilityVerdict.incompatible);
    expect(report.tempOverlapC, isNull);
  });

  test('small tank is incompatible when below minimum', () {
    final report = checker.evaluate([neon, cory], 30);
    expect(report.verdict, CompatibilityVerdict.incompatible);
    expect(report.issues.any((i) => i.message.contains('too small')), isTrue);
  });
}
