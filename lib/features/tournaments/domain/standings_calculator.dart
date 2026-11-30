// ================================================================
// F05 · TABLA DE POSICIONES
// ================================================================
//
// La tabla NO se guarda: se calcula siempre a partir de los
// partidos finalizados con marcador. Por eso:
//
// - Una corrección de resultado (F08) se refleja de inmediato y
//   nunca suma dos veces.
// - Los partidos programados, pospuestos o sin marcador no cuentan.
//
// Reglas del plan de trabajo (sección 3):
//
//   Victoria 3 · Empate 1 · Derrota 0
//   Desempate: el que elija el administrador para el torneo
//   (tiebreakers.dart). Por defecto: diferencia de goles y goles a
//   favor. Al final, el nombre del equipo (orden siempre igual).
// ================================================================

import 'tiebreakers.dart';

const int pointsPerWin = 3;
const int pointsPerDraw = 1;
const int pointsPerLoss = 0;

/// Datos mínimos de un partido para calcular la tabla.
///
/// Se mantiene independiente de Firestore para poder probarlo con
/// pruebas unitarias.
class StandingsMatch {
  const StandingsMatch({
    required this.homeTeamId,
    required this.homeTeamName,
    required this.awayTeamId,
    required this.awayTeamName,
    required this.status,
    this.homeScore,
    this.awayScore,
  });

  final String homeTeamId;
  final String homeTeamName;
  final String awayTeamId;
  final String awayTeamName;
  final String status;
  final int? homeScore;
  final int? awayScore;

  bool get countsForStandings =>
      status == 'completed' &&
      homeScore != null &&
      awayScore != null &&
      homeScore! >= 0 &&
      awayScore! >= 0 &&
      homeTeamId.isNotEmpty &&
      awayTeamId.isNotEmpty &&
      homeTeamId != awayTeamId;
}

class StandingRow {
  const StandingRow({
    required this.position,
    required this.teamId,
    required this.teamName,
    required this.played,
    required this.won,
    required this.drawn,
    required this.lost,
    required this.goalsFor,
    required this.goalsAgainst,
  });

  final int position;
  final String teamId;
  final String teamName;
  final int played;
  final int won;
  final int drawn;
  final int lost;
  final int goalsFor;
  final int goalsAgainst;

  int get goalDifference => goalsFor - goalsAgainst;

  int get points =>
      won * pointsPerWin + drawn * pointsPerDraw + lost * pointsPerLoss;
}

class _Accumulator {
  _Accumulator(this.teamId, this.teamName);

  final String teamId;
  String teamName;
  int won = 0;
  int drawn = 0;
  int lost = 0;
  int goalsFor = 0;
  int goalsAgainst = 0;

  int get played => won + drawn + lost;
  int get goalDifference => goalsFor - goalsAgainst;
  int get points =>
      won * pointsPerWin + drawn * pointsPerDraw + lost * pointsPerLoss;

  void addResult(int scored, int conceded) {
    goalsFor += scored;
    goalsAgainst += conceded;

    if (scored > conceded) {
      won++;
    } else if (scored == conceded) {
      drawn++;
    } else {
      lost++;
    }
  }
}

class StandingsCalculator {
  const StandingsCalculator();

  /// Calcula la tabla.
  ///
  /// Todos los equipos que aparecen en algún partido del torneo
  /// (aunque aún no jueguen) aparecen en la tabla con ceros.
  ///
  /// [teamNames] permite usar el nombre público más reciente
  /// (por ejemplo, el nombre corto de publicTeams).
  List<StandingRow> calculate(
    Iterable<StandingsMatch> matches, {
    Map<String, String> teamNames = const <String, String>{},
    List<Tiebreaker> tiebreakers = defaultTiebreakers,
  }) {
    final counted = matches.where((m) => m.countsForStandings).toList();

    final table = <String, _Accumulator>{};

    _Accumulator entry(String id, String fallbackName) {
      return table.putIfAbsent(
        id,
        () => _Accumulator(id, _pickName(teamNames[id], fallbackName, id)),
      );
    }

    for (final match in matches) {
      if (match.homeTeamId.isEmpty || match.awayTeamId.isEmpty) {
        continue;
      }

      final home = entry(match.homeTeamId, match.homeTeamName);
      final away = entry(match.awayTeamId, match.awayTeamName);

      if (!match.countsForStandings) {
        continue;
      }

      home.addResult(match.homeScore!, match.awayScore!);
      away.addResult(match.awayScore!, match.homeScore!);
    }

    final sorted = _sortGroup(table.values.toList(), [
      'points',
      ...tiebreakers.map((t) => t.value),
    ], counted);

    return <StandingRow>[
      for (var index = 0; index < sorted.length; index++)
        StandingRow(
          position: index + 1,
          teamId: sorted[index].teamId,
          teamName: sorted[index].teamName,
          played: sorted[index].played,
          won: sorted[index].won,
          drawn: sorted[index].drawn,
          lost: sorted[index].lost,
          goalsFor: sorted[index].goalsFor,
          goalsAgainst: sorted[index].goalsAgainst,
        ),
    ];
  }

  /// Ordena aplicando los criterios uno por uno. Los empatados en un
  /// criterio se vuelven a ordenar con el siguiente. El enfrentamiento
  /// directo se calcula SOLO con los partidos entre los empatados.
  static List<_Accumulator> _sortGroup(
    List<_Accumulator> group,
    List<String> criteria,
    List<StandingsMatch> matches,
  ) {
    if (group.length <= 1) return group;

    if (criteria.isEmpty) {
      return group..sort(_compareByName);
    }

    final criterion = criteria.first;
    final rest = criteria.sublist(1);
    final keys = _keysFor(criterion, group, matches);

    // Claves sin repetir (las listas se comparan por su contenido).
    final distinct = <List<int>>[];
    for (final key in keys.values) {
      if (!distinct.any((k) => _sameKey(k, key))) distinct.add(key);
    }

    distinct.sort((a, b) {
      for (var i = 0; i < a.length; i++) {
        final byPart = b[i].compareTo(a[i]);
        if (byPart != 0) return byPart;
      }
      return 0;
    });

    final result = <_Accumulator>[];

    for (final key in distinct) {
      final tied = group.where((e) => _sameKey(keys[e.teamId]!, key)).toList();
      result.addAll(_sortGroup(tied, rest, matches));
    }

    return result;
  }

  static bool _sameKey(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  /// Clave (mayor es mejor) de cada equipo para un criterio.
  static Map<String, List<int>> _keysFor(
    String criterion,
    List<_Accumulator> group,
    List<StandingsMatch> matches,
  ) {
    switch (criterion) {
      case 'points':
        return {
          for (final e in group) e.teamId: [e.points],
        };
      case 'goal_difference':
        return {
          for (final e in group) e.teamId: [e.goalDifference],
        };
      case 'goals_for':
        return {
          for (final e in group) e.teamId: [e.goalsFor],
        };
      case 'wins':
        return {
          for (final e in group) e.teamId: [e.won],
        };
      case 'head_to_head':
        final ids = {for (final e in group) e.teamId};
        final mini = {for (final id in ids) id: _Accumulator(id, id)};

        for (final m in matches) {
          if (ids.contains(m.homeTeamId) && ids.contains(m.awayTeamId)) {
            mini[m.homeTeamId]!.addResult(m.homeScore!, m.awayScore!);
            mini[m.awayTeamId]!.addResult(m.awayScore!, m.homeScore!);
          }
        }

        return {
          for (final id in ids)
            id: [
              mini[id]!.points,
              mini[id]!.goalDifference,
              mini[id]!.goalsFor,
            ],
        };
      default:
        return {
          for (final e in group) e.teamId: [0],
        };
    }
  }

  static int _compareByName(_Accumulator a, _Accumulator b) {
    final byName = a.teamName.toLowerCase().compareTo(b.teamName.toLowerCase());
    if (byName != 0) return byName;

    return a.teamId.compareTo(b.teamId);
  }

  static String _pickName(String? preferred, String fallback, String id) {
    final clean = preferred?.trim() ?? '';
    if (clean.isNotEmpty) return clean;

    final cleanFallback = fallback.trim();
    if (cleanFallback.isNotEmpty) return cleanFallback;

    return id;
  }
}
