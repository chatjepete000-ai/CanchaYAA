import 'dart:async';

import 'package:cancha_ya/features/tournaments/data/match_event_repository.dart';
import 'package:cancha_ya/features/tournaments/data/tournament_schedule_repository.dart';
import 'package:cancha_ya/features/tournaments/domain/match_event.dart';
import 'package:cancha_ya/features/tournaments/presentation/match_events_screen.dart';
import 'package:cancha_ya/features/tournaments/presentation/widgets/tournament_stats_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

MatchEvent _event(
  String id,
  String team,
  MatchEventType type,
  int minute,
  String player, {
  String uid = '',
  String playerIn = '',
}) {
  return MatchEvent(
    id: id,
    matchId: 'm',
    tournamentId: 't',
    teamId: team,
    type: type,
    minute: minute,
    playerName: player,
    playerUserId: uid,
    playerInName: playerIn,
  );
}

class _FakeEvents extends MatchEventRepository {
  _FakeEvents(this.events);

  final List<MatchEvent> events;

  @override
  Stream<List<MatchEvent>> watchForMatch(String matchId) =>
      Stream.value(sortEvents(events));
}

const _match = TournamentMatchRecord(
  id: 'm',
  tournamentId: 't',
  leagueId: 'l',
  roundNumber: 1,
  matchNumber: 1,
  homeTeamId: 'a',
  homeTeamName: 'Águilas',
  awayTeamId: 'b',
  awayTeamName: 'Búhos',
  status: 'completed',
  homeScore: 2,
  awayScore: 1,
);

void main() {
  final events = [
    _event('1', 'a', MatchEventType.goal, 10, 'Juan', uid: 'u1'),
    _event('2', 'a', MatchEventType.penaltyGoal, 50, 'Juan', uid: 'u1'),
    _event('3', 'b', MatchEventType.ownGoal, 70, 'Pepe'),
    _event('4', 'b', MatchEventType.yellow, 30, 'Luis'),
    _event('5', 'b', MatchEventType.red, 80, 'Luis'),
    _event('6', 'a', MatchEventType.yellow, 5, 'Juan', uid: 'u1'),
    _event('7', 'a', MatchEventType.sub, 60, 'Juan', playerIn: 'Beto'),
  ];

  group('eventos y estadísticas', () {
    test('valida lo que captura el administrador', () {
      expect(
        validateMatchEvent(type: MatchEventType.goal, minute: 131, playerName: 'A'),
        contains('minuto'),
      );
      expect(
        validateMatchEvent(type: MatchEventType.goal, minute: 10, playerName: ' '),
        isNotNull,
      );
      expect(
        validateMatchEvent(
          type: MatchEventType.sub,
          minute: 10,
          playerName: 'A',
          playerInName: 'a',
        ),
        contains('mismo'),
      );
      expect(
        validateMatchEvent(type: MatchEventType.red, minute: 0, playerName: 'A'),
        isNull,
      );
    });

    test('ordena por minuto y cuenta goles por equipo (autogol incluido)', () {
      final sorted = sortEvents(events);
      expect(sorted.first.minute, 5);
      expect(goalsByTeam(events), {'a': 2, 'b': 1});
    });

    test('goleadores sin autogoles y tarjetas por jugador', () {
      final scorers = topScorers(events);
      expect(scorers.length, 1);
      expect(scorers.first.playerName, 'Juan');
      expect(scorers.first.goals, 2);

      final cards = cardLeaders(events);
      expect(cards.first.playerName, 'Luis');
      expect(cards.first.reds, 1);
      expect(cards.first.yellows, 1);
      expect(cards[1].playerName, 'Juan');
    });

    test('lee documentos y descarta los inválidos', () {
      expect(MatchEvent.fromMap('x', {'type': 'corner', 'minute': 3}), isNull);
      final event = MatchEvent.fromMap('y', {
        'type': 'sub',
        'minute': 61,
        'teamId': 'a',
        'playerName': 'Juan',
        'playerInName': 'Beto',
      });
      expect(event!.description, "61' Cambio · Entra Beto, sale Juan");
    });
  });

  testWidgets('el resumen del partido se ve en 320 px (solo lectura)',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: MatchEventsScreen(
          match: _match,
          repository: _FakeEvents(events),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('2 - 1'), findsOneWidget);
    expect(find.text('Agregar evento'), findsNothing);
    expect(find.text('Entra Beto · sale Juan'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('las estadísticas muestran goleadores y tarjetas',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: TournamentStatsView(events: events, teams: const {}),
        ),
      ),
    );

    expect(find.text('Goleadores'), findsOneWidget);
    expect(find.text('Tarjetas'), findsOneWidget);
    expect(find.text('Juan'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
