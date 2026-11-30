import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/empty_state_card.dart';
import '../../../teams/domain/public_team.dart';
import '../../domain/match_event.dart';
import 'tournament_widgets.dart';

/// Goleadores y tarjetas del torneo, calculados con los eventos que
/// captura el administrador. Sin eventos, explica cómo se llenan.
class TournamentStatsView extends StatelessWidget {
  const TournamentStatsView({
    super.key,
    required this.events,
    required this.teams,
  });

  final List<MatchEvent> events;
  final Map<String, PublicTeam> teams;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scorers = topScorers(events);
    final cards = cardLeaders(events);

    if (scorers.isEmpty && cards.isEmpty) {
      return ListView(
        padding: const EdgeInsets.all(18),
        children: const [
          EmptyStateCard(
            icon: CupertinoIcons.chart_bar_alt_fill,
            title: 'Sin estadísticas todavía',
            message: 'Aparecerán cuando el administrador capture los goles '
                'y las tarjetas de los partidos.',
          ),
        ],
      );
    }

    String teamName(String teamId) =>
        teamDisplayName(teams, teamId, 'Equipo');

    TextStyle? title() =>
        theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900);

    return ListView(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 32),
      children: [
        Text('Goleadores', style: title()),
        const SizedBox(height: 8),
        if (scorers.isEmpty)
          const Text('Todavía no hay goles capturados.')
        else
          for (var i = 0; i < scorers.length && i < 15; i++)
            _StatRow(
              rank: i + 1,
              name: scorers[i].playerName,
              team: teams[scorers[i].teamId],
              teamName: teamName(scorers[i].teamId),
              trailing: Text(
                '${scorers[i].goals}',
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
            ),
        const SizedBox(height: 22),
        Text('Tarjetas', style: title()),
        const SizedBox(height: 8),
        if (cards.isEmpty)
          const Text('Sin tarjetas capturadas.')
        else
          for (var i = 0; i < cards.length && i < 15; i++)
            _StatRow(
              rank: i + 1,
              name: cards[i].playerName,
              team: teams[cards[i].teamId],
              teamName: teamName(cards[i].teamId),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (cards[i].yellows > 0)
                    _CardCount(
                      color: const Color(0xFFF2B705),
                      count: cards[i].yellows,
                    ),
                  if (cards[i].reds > 0)
                    _CardCount(
                      color: const Color(0xFFC62828),
                      count: cards[i].reds,
                    ),
                ],
              ),
            ),
      ],
    );
  }
}

class _StatRow extends StatelessWidget {
  const _StatRow({
    required this.rank,
    required this.name,
    required this.team,
    required this.teamName,
    required this.trailing,
  });

  final int rank;
  final String name;
  final PublicTeam? team;
  final String teamName;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 26,
            child: Text(
              '$rank',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                color: theme.colorScheme.primary,
              ),
            ),
          ),
          TeamCrest(team: team, size: 30),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  teamName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          trailing,
        ],
      ),
    );
  }
}

class _CardCount extends StatelessWidget {
  const _CardCount({required this.color, required this.count});

  final Color color;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 11,
            height: 15,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Text('$count', style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
