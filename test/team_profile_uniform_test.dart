import 'package:cancha_ya/features/teams/data/team_match_repository.dart';
import 'package:cancha_ya/features/teams/domain/public_team.dart';
import 'package:cancha_ya/features/teams/domain/team_models.dart';
import 'package:cancha_ya/features/teams/domain/team_uniform.dart';
import 'package:cancha_ya/features/teams/presentation/widgets/team_uniform_widgets.dart';
import 'package:cancha_ya/features/tournaments/domain/standings_calculator.dart';
import 'package:cancha_ya/features/tournaments/presentation/public_team_profile_screen.dart';
import 'package:cancha_ya/features/tournaments/presentation/widgets/tournament_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

TeamMatchSummary _match(
  String id,
  String home,
  String away, {
  int round = 1,
  int? homeScore,
  int? awayScore,
}) {
  return TeamMatchSummary(
    id: id,
    tournamentId: 't',
    leagueId: 'l',
    homeTeamId: home,
    homeTeamName: home.toUpperCase(),
    awayTeamId: away,
    awayTeamName: away.toUpperCase(),
    status: homeScore == null ? 'scheduled' : 'completed',
    homeScore: homeScore,
    awayScore: awayScore,
    roundNumber: round,
  );
}

void main() {
  group('uniforme', () {
    test('colores válidos y resumen', () {
      expect(isValidUniformColor(''), isTrue);
      expect(isValidUniformColor('#C62828'), isTrue);
      expect(isValidUniformColor('#c62828'), isFalse);
      expect(isValidUniformColor('red'), isFalse);
      expect(colorValueFromHex('#C62828'), 0xFFC62828);
      expect(
        uniformSummary(description: '', primary: '#C62828', secondary: '#111111'),
        'Playera rojo, short negro',
      );
      expect(
        uniformSummary(description: ' Rojo y negro ', primary: '', secondary: ''),
        'Rojo y negro',
      );
      expect(cleanUniformDescription('x' * 100).length, maxUniformDescriptionLength);
    });

    test('la paleta solo tiene colores válidos para las reglas', () {
      for (final option in uniformPalette) {
        expect(isValidUniformColor(option.hex), isTrue, reason: option.hex);
      }
    });

    test('el equipo lee los colores guardados', () {
      final team = Team.fromMap('a', {
        'name': 'A',
        'leagueId': 'l',
        'tournamentId': 't',
        'status': 'active',
        'uniformPrimaryColor': '#1565C0',
      });

      expect(team.hasUniform, isTrue);
      expect(team.uniformSecondaryColor, '');
      expect(team.toMap().containsKey('uniformPrimaryColor'), isFalse);
    });

    testWidgets('la playera se dibuja sin errores', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: UniformShirt(primary: '#C62828', secondary: ''),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('ficha pública y resaltado', () {
    final teams = {
      'a': const PublicTeam(id: 'a', name: 'Águilas', leagueId: 'l', tournamentId: 't'),
      'b': const PublicTeam(id: 'b', name: 'Búhos', leagueId: 'l', tournamentId: 't'),
    };

    final matches = [
      _match('m1', 'a', 'b', homeScore: 2, awayScore: 1),
      _match('m2', 'b', 'a', round: 2, homeScore: 0, awayScore: 0),
      _match('m3', 'a', 'b', round: 3),
    ];

    testWidgets('muestra posición, forma y partidos sin la plantilla',
        (tester) async {
      tester.view.physicalSize = const Size(320, 1400);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          home: PublicTeamProfileScreen(
            teamId: 'a',
            teamName: 'Águilas',
            tournamentName: 'Apertura',
            row: const StandingRow(
              position: 1,
              teamId: 'a',
              teamName: 'Águilas',
              played: 2,
              won: 1,
              drawn: 1,
              lost: 0,
              goalsFor: 2,
              goalsAgainst: 1,
            ),
            matches: matches,
            teams: teams,
            isMyTeam: true,
          ),
        ),
      );

      expect(find.text('1°'), findsOneWidget);
      expect(find.text('4 pts'), findsOneWidget);
      expect(find.text('Tu equipo'), findsOneWidget);
      // Forma: el más reciente primero (empate en J2, victoria en J1).
      expect(find.text('E'), findsWidgets);
      expect(find.text('G'), findsWidgets);
      expect(find.textContaining('solo los ve el equipo'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('la tarjeta resaltada dice "Tu equipo"', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: TournamentMatchCard(
              match: matches.first,
              teams: teams,
              highlighted: true,
            ),
          ),
        ),
      );

      expect(find.text('Tu equipo'), findsOneWidget);
    });
  });
}
