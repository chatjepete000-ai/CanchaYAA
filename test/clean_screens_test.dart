import 'package:cancha_ya/core/widgets/clean_ui.dart';
import 'package:cancha_ya/features/courts/domain/court.dart';
import 'package:cancha_ya/features/home/presentation/global_search_screen.dart';
import 'package:cancha_ya/features/home/presentation/home_dashboard.dart';
import 'package:cancha_ya/features/leagues/domain/league_models.dart';
import 'package:cancha_ya/features/teams/domain/public_team.dart';
import 'package:cancha_ya/features/tournaments/domain/public_tournament.dart';
import 'package:cancha_ya/features/tournaments/presentation/tournaments_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(Widget child) => MaterialApp(home: Scaffold(body: child));

const _tournaments = [
  PublicTournament(id: '1', leagueId: 'l', name: 'Apertura', category: 'Libre', city: 'Montemorelos', format: TournamentFormat.football7, status: TournamentStatus.active),
  PublicTournament(id: '2', leagueId: 'l', name: 'Copa Juvenil', category: 'Sub-17', city: 'Linares', format: TournamentFormat.football11, status: TournamentStatus.registration),
  PublicTournament(id: '3', leagueId: 'l', name: 'Clausura', category: 'Libre', city: 'Allende', format: TournamentFormat.football7, status: TournamentStatus.finished),
];

void main() {
  setUp(() {});

  testWidgets('Torneos: filtros, búsqueda y ciudad primero en 320 px',
      (tester) async {
    tester.view.physicalSize = const Size(320, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_app(TournamentsView(
      tournaments: _tournaments,
      isInMyCity: (t) => t.city == 'Linares',
    )));

    // La de la ciudad elegida va primero.
    final first = tester.getTopLeft(find.text('Copa Juvenil')).dy;
    final second = tester.getTopLeft(find.text('Apertura')).dy;
    expect(first, lessThan(second));
    expect(find.text('En tu ciudad'), findsWidgets);

    final tabCurso = find.descendant(of: find.byType(CleanTabs), matching: find.text('En curso'));
    await tester.ensureVisible(tabCurso);
    await tester.pump();
    await tester.tap(tabCurso);
    await tester.pump();
    expect(find.text('Apertura'), findsOneWidget);
    expect(find.text('Clausura'), findsNothing);

    final tabTodos = find.descendant(of: find.byType(CleanTabs), matching: find.text('Todos'));
    await tester.ensureVisible(tabTodos);
    await tester.pump();
    await tester.tap(tabTodos);
    await tester.enterText(find.byType(TextField), 'clausura');
    await tester.pump();
    expect(find.text('Clausura'), findsOneWidget);
    expect(find.text('Apertura'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Buscar encuentra torneos, equipos y canchas sin acentos',
      (tester) async {
    await tester.pumpWidget(_app(SearchResultsView(
      query: 'mont',
      onQueryChanged: (_) {},
      tournaments: _tournaments,
      teams: const [PublicTeam(id: 'x', name: 'Monterrey FC', leagueId: 'l', tournamentId: '1')],
      courts: const [Court(id: 'c', name: 'Unidad', address: 'Centro', city: 'Montemorelos')],
    )));

    expect(find.text('Torneos'), findsOneWidget);
    expect(find.text('Apertura'), findsWidgets);
    expect(find.text('Monterrey FC'), findsOneWidget);
    expect(find.text('Unidad'), findsOneWidget);
    expect(SearchResultsView.matches('Montemorelos', 'MONTÉ'), isTrue);
  });

  testWidgets('Inicio sin equipo invita a unirse y los accesos responden',
      (tester) async {
    tester.view.physicalSize = const Size(320, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    var teamsTaps = 0;

    await tester.pumpWidget(_app(SingleChildScrollView(
      child: HomeDashboardView(
        data: const HomeSnapshot(city: 'Linares'),
        onOpenTeams: () => teamsTaps++,
      ),
    )));

    expect(find.text('Aún no tienes equipo'), findsOneWidget);
    expect(find.text('Sin torneos en Linares'), findsOneWidget);

    await tester.tap(find.text('Mi equipo'));
    expect(teamsTaps, 1);
    expect(tester.takeException(), isNull);
  });
}
