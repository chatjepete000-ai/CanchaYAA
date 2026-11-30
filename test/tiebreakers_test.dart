import 'package:cancha_ya/features/tournaments/domain/standings_calculator.dart';
import 'package:cancha_ya/features/tournaments/domain/tiebreakers.dart';
import 'package:flutter_test/flutter_test.dart';

StandingsMatch _m(String home, String away, int hs, int as) => StandingsMatch(
      homeTeamId: home,
      homeTeamName: home,
      awayTeamId: away,
      awayTeamName: away,
      status: 'completed',
      homeScore: hs,
      awayScore: as,
    );

void main() {
  test('lee la lista guardada o usa la de siempre', () {
    expect(tiebreakersFrom(null), defaultTiebreakers);
    expect(tiebreakersFrom(['wins', 'wins']), defaultTiebreakers);
    expect(tiebreakersFrom(['fair_play']), defaultTiebreakers);
    expect(
      tiebreakersFrom(['head_to_head', 'goals_for']),
      [Tiebreaker.headToHead, Tiebreaker.goalsFor],
    );
    expect(tiebreakerValues(defaultTiebreakers), ['goal_difference', 'goals_for']);
  });

  // A y B empatan a 3 puntos. B tiene mejor diferencia de goles,
  // pero A le ganó a B en el partido directo.
  final matches = [
    _m('A', 'B', 1, 0),
    _m('B', 'C', 5, 0),
    _m('C', 'A', 1, 0),
  ];

  test('por defecto desempata por diferencia de goles', () {
    final table = const StandingsCalculator().calculate(matches);
    expect(table.map((r) => r.teamId).take(2), ['B', 'A']);
  });

  test('con enfrentamiento directo primero, gana quien ganó el partido', () {
    final table = const StandingsCalculator().calculate(
      matches,
      tiebreakers: const [Tiebreaker.headToHead, Tiebreaker.goalDifference],
    );
    // Los tres tienen 3 puntos; entre los tres el directo empata en
    // puntos (cada uno ganó uno), así que decide la diferencia de goles
    // del mini torneo: B +4, A 0, C -4.
    expect(table.map((r) => r.teamId), ['B', 'A', 'C']);
  });

  test('enfrentamiento directo entre dos empatados', () {
    final twoTied = [
      _m('A', 'B', 1, 0),
      _m('B', 'C', 6, 0),
      _m('A', 'C', 0, 0),
      _m('B', 'D', 0, 0),
    ];
    // A: 4 pts (DG +1). B: 4 pts (DG +5). A le ganó a B.
    final byDefault = const StandingsCalculator().calculate(twoTied);
    expect(byDefault.first.teamId, 'B');

    final byH2H = const StandingsCalculator().calculate(
      twoTied,
      tiebreakers: const [Tiebreaker.headToHead],
    );
    expect(byH2H.first.teamId, 'A');
    expect(byH2H.map((r) => r.position), [1, 2, 3, 4]);
  });

  test('más partidos ganados', () {
    final games = [
      _m('A', 'B', 1, 0),
      _m('A', 'C', 0, 1),
      _m('B', 'D', 0, 0),
      _m('B', 'E', 0, 0),
      _m('B', 'F', 0, 0),
    ];
    // A: 3 pts (1G). B: 3 pts (3E). Con "ganados", A va antes.
    final table = const StandingsCalculator().calculate(
      games,
      tiebreakers: const [Tiebreaker.wins],
    );
    final a = table.indexWhere((r) => r.teamId == 'A');
    final b = table.indexWhere((r) => r.teamId == 'B');
    expect(a, lessThan(b));
  });
}
