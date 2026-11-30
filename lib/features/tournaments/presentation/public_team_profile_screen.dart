import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state_card.dart';
import '../../teams/data/team_match_repository.dart';
import '../../teams/domain/public_team.dart';
import '../domain/standings_calculator.dart';
import 'widgets/tournament_widgets.dart';

// ================================================================
// FICHA PÚBLICA DEL EQUIPO
// ================================================================
//
// Solo usa datos públicos: publicTeams (nombre, nombre corto y
// escudo), la tabla calculada y los partidos del torneo. La plantilla
// (nombres, fotos, correos) es privada del equipo y NO se muestra.
// ================================================================

class PublicTeamProfileScreen extends StatelessWidget {
  const PublicTeamProfileScreen({
    super.key,
    required this.teamId,
    required this.teamName,
    required this.tournamentName,
    required this.row,
    required this.matches,
    required this.teams,
    this.isMyTeam = false,
  });

  final String teamId;
  final String teamName;
  final String tournamentName;
  final StandingRow? row;
  final List<TeamMatchSummary> matches;
  final Map<String, PublicTeam> teams;
  final bool isMyTeam;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final team = teams[teamId];

    final mine = matches
        .where((m) => m.homeTeamId == teamId || m.awayTeamId == teamId)
        .toList();

    final results = mine.where((m) => m.isCompleted && m.hasResult).toList()
      ..sort((a, b) => b.roundNumber.compareTo(a.roundNumber));

    final upcoming = mine.where((m) => !m.isCompleted).toList()
      ..sort((a, b) {
        final ad = a.startsAt, bd = b.startsAt;
        if (ad == null && bd == null) {
          return a.roundNumber.compareTo(b.roundNumber);
        }
        if (ad == null) return 1;
        if (bd == null) return -1;
        return ad.compareTo(bd);
      });

    final form = [for (final match in results.take(5)) _resultLetter(match)];

    return Scaffold(
      appBar: AppBar(title: const Text('Ficha del equipo')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Center(child: TeamCrest(team: team, size: 96)),
          const SizedBox(height: 14),
          Text(
            team?.name.trim().isNotEmpty == true ? team!.name : teamName,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          if (team != null &&
              team.shortName.trim().isNotEmpty &&
              team.shortName.trim() != team.name.trim())
            Text(
              team.shortName,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: 6),
          Text(
            tournamentName,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),
          if (isMyTeam) ...[
            const SizedBox(height: 10),
            Center(
              child: Chip(
                avatar: const Icon(CupertinoIcons.star_fill, size: 16),
                label: const Text('Tu equipo'),
                backgroundColor: colors.primaryContainer,
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (row == null)
            const EmptyStateCard(
              icon: CupertinoIcons.chart_bar,
              title: 'Todavía sin estadísticas',
              message: 'Aparecerán cuando el equipo juegue su primer partido.',
            )
          else ...[
            _PositionCard(row: row!),
            if (form.isNotEmpty) ...[
              const SizedBox(height: 12),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(right: 4),
                    child: Text(
                      'Últimos partidos',
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  for (final letter in form) _FormBadge(letter: letter),
                ],
              ),
            ],
          ],
          const SizedBox(height: 20),
          Text(
            'Próximos partidos',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          if (upcoming.isEmpty)
            Text(
              'No tiene partidos pendientes.',
              style: theme.textTheme.bodyMedium,
            )
          else
            for (final match in upcoming.take(5))
              TournamentMatchCard(match: match, teams: teams),
          const SizedBox(height: 12),
          Text(
            'Resultados',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          if (results.isEmpty)
            Text('Aún no tiene resultados.', style: theme.textTheme.bodyMedium)
          else
            for (final match in results)
              TournamentMatchCard(match: match, teams: teams),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                CupertinoIcons.lock,
                size: 16,
                color: colors.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'La plantilla y los datos de los jugadores solo los ve el '
                  'equipo.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// G, E o P desde el punto de vista de este equipo.
  String _resultLetter(TeamMatchSummary match) {
    final home = match.homeTeamId == teamId;
    final mine = home ? match.homeScore! : match.awayScore!;
    final rival = home ? match.awayScore! : match.homeScore!;

    if (mine > rival) return 'G';
    if (mine < rival) return 'P';
    return 'E';
  }
}

class _PositionCard extends StatelessWidget {
  const _PositionCard({required this.row});

  final StandingRow row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    Widget stat(String label, String value) => Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          Text(label, style: theme.textTheme.bodySmall),
        ],
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                '${row.position}°',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  color: colors.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'lugar de la tabla',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '${row.points} pts',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              stat('PJ', '${row.played}'),
              stat('G', '${row.won}'),
              stat('E', '${row.drawn}'),
              stat('P', '${row.lost}'),
              stat('GF', '${row.goalsFor}'),
              stat('GC', '${row.goalsAgainst}'),
              stat('DG', '${row.goalDifference}'),
            ],
          ),
        ],
      ),
    );
  }
}

class _FormBadge extends StatelessWidget {
  const _FormBadge({required this.letter});

  final String letter;

  @override
  Widget build(BuildContext context) {
    final color = switch (letter) {
      'G' => const Color(0xFF0E7A3E),
      'P' => const Color(0xFFB3261E),
      _ => const Color(0xFF6B6B6B),
    };

    return Container(
      width: 26,
      height: 26,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: Text(
        letter,
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 12,
        ),
      ),
    );
  }
}
