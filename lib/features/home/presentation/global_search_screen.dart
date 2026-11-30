import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/clean_ui.dart';
import '../../courts/data/court_repository.dart';
import '../../courts/domain/court.dart';
import '../../courts/presentation/courts_screen.dart';
import '../../location/domain/user_location.dart';
import '../../teams/data/public_team_repository.dart';
import '../../teams/domain/public_team.dart';
import '../../tournaments/data/public_tournament_repository.dart';
import '../../tournaments/domain/public_tournament.dart';
import '../../tournaments/presentation/tournament_detail_screen.dart';
import '../../tournaments/presentation/widgets/tournament_widgets.dart';

// ================================================================
// BUSCAR (canchas, equipos y torneos)
// ================================================================
//
// Busca en datos que cualquier usuario con sesión puede leer:
// courts, publicTeams y publicTournaments. Filtra en el teléfono
// (sin acentos ni mayúsculas). Un equipo abre su torneo.
// ================================================================

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  late final Stream<List<Court>> _courts = CourtRepository().watchCourts();
  late final Stream<List<PublicTeam>> _teams =
      PublicTeamRepository().watchAllTeams();
  late final Stream<List<PublicTournament>> _tournaments =
      PublicTournamentRepository().watchListedTournaments();

  String _query = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buscar')),
      body: StreamBuilder<List<PublicTournament>>(
        stream: _tournaments,
        builder: (context, tSnap) => StreamBuilder<List<PublicTeam>>(
          stream: _teams,
          builder: (context, teamSnap) => StreamBuilder<List<Court>>(
            stream: _courts,
            builder: (context, cSnap) => SearchResultsView(
              query: _query,
              onQueryChanged: (value) => setState(() => _query = value),
              tournaments: tSnap.data ?? const [],
              teams: teamSnap.data ?? const [],
              courts: cSnap.data ?? const [],
            ),
          ),
        ),
      ),
    );
  }
}

/// Resultados de búsqueda (sin Firebase, para probarla).
class SearchResultsView extends StatelessWidget {
  const SearchResultsView({
    super.key,
    required this.query,
    required this.onQueryChanged,
    required this.tournaments,
    required this.teams,
    required this.courts,
  });

  final String query;
  final ValueChanged<String> onQueryChanged;
  final List<PublicTournament> tournaments;
  final List<PublicTeam> teams;
  final List<Court> courts;

  static bool matches(String text, String query) =>
      normalizePlaceName(text).contains(normalizePlaceName(query));

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = query.trim();
    final ready = q.length >= 2;

    final foundTournaments = !ready
        ? const <PublicTournament>[]
        : tournaments
            .where((t) => matches('${t.name} ${t.category} ${t.city}', q))
            .take(10)
            .toList();
    final foundTeams = !ready
        ? const <PublicTeam>[]
        : teams
            .where((t) => matches('${t.name} ${t.shortName}', q))
            .take(10)
            .toList();
    final foundCourts = !ready
        ? const <Court>[]
        : courts
            .where((c) => c.active)
            .where((c) => matches('${c.name} ${c.address} ${c.city}', q))
            .take(10)
            .toList();

    final tournamentById = {for (final t in tournaments) t.id: t};

    Widget section(String title) => Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 4),
          child: Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
        );

    final nothing =
        foundTournaments.isEmpty && foundTeams.isEmpty && foundCourts.isEmpty;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        TextField(
          autofocus: true,
          onChanged: onQueryChanged,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Canchas, equipos o torneos',
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor:
                theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.6),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (!ready)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              'Escribe al menos 2 letras.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          )
        else if (nothing)
          Padding(
            padding: const EdgeInsets.only(top: 24),
            child: Text(
              'Sin resultados para "$q".',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        if (foundTournaments.isNotEmpty) ...[
          section('Torneos'),
          for (final t in foundTournaments)
            CleanRow(
              leading: const CleanIconBox(icon: CupertinoIcons.star_circle_fill),
              title: t.name,
              subtitle: [t.category, t.city]
                  .where((x) => x.isNotEmpty)
                  .join(' · '),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => TournamentDetailScreen(tournament: t),
                ),
              ),
            ),
        ],
        if (foundTeams.isNotEmpty) ...[
          section('Equipos'),
          for (final team in foundTeams)
            CleanRow(
              leading: TeamCrest(team: team, size: 46),
              title: team.name,
              subtitle: tournamentById[team.tournamentId]?.name ??
                  'Torneo no publicado',
              onTap: tournamentById[team.tournamentId] == null
                  ? null
                  : () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => TournamentDetailScreen(
                            tournament: tournamentById[team.tournamentId]!,
                          ),
                        ),
                      ),
            ),
        ],
        if (foundCourts.isNotEmpty) ...[
          section('Canchas'),
          for (final court in foundCourts)
            CleanRow(
              leading: const CleanIconBox(icon: CupertinoIcons.location_fill),
              title: court.name,
              subtitle: '${court.sport} · ${court.city}',
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: const Text('Cancha')),
                    body: CourtDetail(court: court),
                  ),
                ),
              ),
            ),
        ],
      ],
    );
  }
}
