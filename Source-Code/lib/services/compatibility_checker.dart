import '../models/fish_species.dart';

enum CompatibilityVerdict { safe, caution, incompatible }

class CompatibilityIssue {
  const CompatibilityIssue({
    required this.verdict,
    required this.message,
  });

  final CompatibilityVerdict verdict;
  final String message;
}

class CompatibilityReport {
  const CompatibilityReport({
    required this.verdict,
    required this.issues,
    required this.minTankLiters,
    required this.phOverlap,
    required this.tempOverlapC,
  });

  final CompatibilityVerdict verdict;
  final List<CompatibilityIssue> issues;
  final double minTankLiters;
  final ({double min, double max})? phOverlap;
  final ({double min, double max})? tempOverlapC;

  bool get hasOverlap => phOverlap != null && tempOverlapC != null;
}

class CompatibilityChecker {
  const CompatibilityChecker();

  CompatibilityReport evaluate(List<FishSpecies> species, double tankLiters) {
    if (species.length < 2) {
      return CompatibilityReport(
        verdict: CompatibilityVerdict.caution,
        issues: const [
          CompatibilityIssue(
            verdict: CompatibilityVerdict.caution,
            message: 'Select at least two species to check compatibility.',
          ),
        ],
        minTankLiters: species.isEmpty ? 0 : species.first.minTankLiters,
        phOverlap: species.isEmpty
            ? null
            : (min: species.first.minPh, max: species.first.maxPh),
        tempOverlapC: species.isEmpty
            ? null
            : (min: species.first.minTempC, max: species.first.maxTempC),
      );
    }

    final issues = <CompatibilityIssue>[];
    final minTankLiters = species
        .map((s) => s.minTankLiters)
        .reduce((a, b) => a > b ? a : b);

    if (tankLiters < minTankLiters) {
      issues.add(CompatibilityIssue(
        verdict: CompatibilityVerdict.incompatible,
        message:
            'Tank size ${tankLiters.toStringAsFixed(0)} L is too small. This group needs at least ${minTankLiters.toStringAsFixed(0)} L.',
      ));
    }

    final phOverlap = _overlap(species.map((s) => (min: s.minPh, max: s.maxPh)));
    if (phOverlap == null) {
      issues.add(const CompatibilityIssue(
        verdict: CompatibilityVerdict.incompatible,
        message: 'No shared pH range. These species need different water chemistry.',
      ));
    } else if ((phOverlap.max - phOverlap.min) < 0.3) {
      issues.add(CompatibilityIssue(
        verdict: CompatibilityVerdict.caution,
        message:
            'Shared pH range is narrow (${phOverlap.min.toStringAsFixed(1)}-${phOverlap.max.toStringAsFixed(1)}). Keep parameters very stable.',
      ));
    }

    final tempOverlap =
        _overlap(species.map((s) => (min: s.minTempC, max: s.maxTempC)));
    if (tempOverlap == null) {
      issues.add(const CompatibilityIssue(
        verdict: CompatibilityVerdict.incompatible,
        message: 'No shared temperature range. These species need different temperatures.',
      ));
    } else if ((tempOverlap.max - tempOverlap.min) < 2) {
      issues.add(CompatibilityIssue(
        verdict: CompatibilityVerdict.caution,
        message:
            'Shared temperature range is tight (${tempOverlap.min.toStringAsFixed(0)}-${tempOverlap.max.toStringAsFixed(0)}°C).',
      ));
    }

    for (var i = 0; i < species.length; i++) {
      for (var j = i + 1; j < species.length; j++) {
        final a = species[i];
        final b = species[j];
        _checkPair(a, b, issues);
        _checkPair(b, a, issues);
      }
    }

    final hasAggressive =
        species.any((s) => s.temperament == Temperament.aggressive);
    final hasPeaceful =
        species.any((s) => s.temperament == Temperament.peaceful);
    if (hasAggressive && hasPeaceful) {
      issues.add(const CompatibilityIssue(
        verdict: CompatibilityVerdict.incompatible,
        message: 'Aggressive and peaceful species are mixed. This can cause injury or stress.',
      ));
    }

    final finNippers = species.where((s) => s.finNipper).toList();
    final longFinTargets = species.where(
      (s) => s.incompatibleTags.contains('long_fin') || s.id == 'guppy' || s.id == 'angelfish' || s.id == 'betta',
    );
    if (finNippers.isNotEmpty && longFinTargets.any((t) => !t.finNipper)) {
      issues.add(CompatibilityIssue(
        verdict: CompatibilityVerdict.caution,
        message:
            'Fin-nippers (${finNippers.map((s) => s.commonName).join(', ')}) may harass long-finned tankmates.',
      ));
    }

    final deduped = <String>{};
    final uniqueIssues = issues.where((i) => deduped.add('${i.verdict.name}:${i.message}')).toList();

    final verdict = uniqueIssues.any((i) => i.verdict == CompatibilityVerdict.incompatible)
        ? CompatibilityVerdict.incompatible
        : uniqueIssues.any((i) => i.verdict == CompatibilityVerdict.caution)
            ? CompatibilityVerdict.caution
            : CompatibilityVerdict.safe;

    if (uniqueIssues.isEmpty) {
      uniqueIssues.add(const CompatibilityIssue(
        verdict: CompatibilityVerdict.safe,
        message: 'These species share compatible water needs and temperaments.',
      ));
    }

    return CompatibilityReport(
      verdict: verdict,
      issues: uniqueIssues,
      minTankLiters: minTankLiters,
      phOverlap: phOverlap,
      tempOverlapC: tempOverlap,
    );
  }

  void _checkPair(FishSpecies a, FishSpecies b, List<CompatibilityIssue> issues) {
    for (final tag in a.incompatibleTags) {
      final hit = b.id == tag ||
          b.incompatibleTags.contains(tag) ||
          (tag == 'long_fin' && (b.id == 'betta' || b.id == 'guppy' || b.id == 'angelfish')) ||
          (tag == 'large_predator' && b.temperament == Temperament.aggressive) ||
          (tag == 'very_small_fish' && b.minTankLiters <= 40 && b.temperament == Temperament.peaceful);
      if (hit) {
        issues.add(CompatibilityIssue(
          verdict: tag == 'large_predator' || tag == 'betta'
              ? CompatibilityVerdict.incompatible
              : CompatibilityVerdict.caution,
          message: '${a.commonName} may not mix well with ${b.commonName} ($tag).',
        ));
      }
    }
    if (a.id == 'betta' && b.id == 'betta') {
      issues.add(const CompatibilityIssue(
        verdict: CompatibilityVerdict.incompatible,
        message: 'Two Bettas should not be kept together.',
      ));
    }
  }

  ({double min, double max})? _overlap(Iterable<({double min, double max})> ranges) {
    final list = ranges.toList();
    var min = list.first.min;
    var max = list.first.max;
    for (final r in list.skip(1)) {
      if (r.min > min) min = r.min;
      if (r.max < max) max = r.max;
    }
    if (min > max) return null;
    return (min: min, max: max);
  }

  static String verdictLabel(CompatibilityVerdict verdict) => switch (verdict) {
        CompatibilityVerdict.safe => 'Safe',
        CompatibilityVerdict.caution => 'Caution',
        CompatibilityVerdict.incompatible => 'Incompatible',
      };
}
