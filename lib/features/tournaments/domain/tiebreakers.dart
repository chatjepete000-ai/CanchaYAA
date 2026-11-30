// ================================================================
// CRITERIOS DE DESEMPATE (configurables por torneo)
// ================================================================
//
// tournaments/{id}.tiebreakers y publicTournaments/{id}.tiebreakers:
// lista ordenada de 1 a 4 criterios sin repetir. Si el torneo no la
// tiene, se usa la de siempre: diferencia de goles y goles a favor.
//
// Siempre se aplican primero los PUNTOS y, al final, el nombre del
// equipo (para que el orden nunca sea al azar).
// ================================================================

enum Tiebreaker { goalDifference, goalsFor, headToHead, wins }

extension TiebreakerX on Tiebreaker {
  String get value {
    switch (this) {
      case Tiebreaker.goalDifference:
        return 'goal_difference';
      case Tiebreaker.goalsFor:
        return 'goals_for';
      case Tiebreaker.headToHead:
        return 'head_to_head';
      case Tiebreaker.wins:
        return 'wins';
    }
  }

  String get label {
    switch (this) {
      case Tiebreaker.goalDifference:
        return 'Diferencia de goles';
      case Tiebreaker.goalsFor:
        return 'Goles a favor';
      case Tiebreaker.headToHead:
        return 'Enfrentamiento directo';
      case Tiebreaker.wins:
        return 'Más partidos ganados';
    }
  }

  static Tiebreaker? fromValue(String? value) {
    for (final item in Tiebreaker.values) {
      if (item.value == value) return item;
    }
    return null;
  }
}

const List<Tiebreaker> defaultTiebreakers = [
  Tiebreaker.goalDifference,
  Tiebreaker.goalsFor,
];

/// Lee la lista guardada; si falta o no es válida, la de siempre.
List<Tiebreaker> tiebreakersFrom(dynamic value) {
  if (value is! List || value.isEmpty || value.length > 4) {
    return defaultTiebreakers;
  }

  final result = <Tiebreaker>[];

  for (final item in value) {
    final parsed = TiebreakerX.fromValue(item is String ? item : null);
    if (parsed == null || result.contains(parsed)) return defaultTiebreakers;
    result.add(parsed);
  }

  return result;
}

List<String> tiebreakerValues(List<Tiebreaker> items) =>
    [for (final item in items) item.value];
