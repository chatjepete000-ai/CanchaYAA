import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/clean_ui.dart';
import '../../courts/presentation/courts_screen.dart';
import '../../location/data/location_controller.dart';
import '../../teams/data/public_team_repository.dart';
import '../../teams/data/team_match_repository.dart';
import '../../teams/data/team_repository.dart';
import '../../teams/domain/public_team.dart';
import '../../teams/domain/team_models.dart';
import '../../tournaments/data/public_tournament_repository.dart';
import '../../tournaments/domain/public_tournament.dart';
import '../../tournaments/presentation/widgets/tournament_widgets.dart';

// ================================================================
// INICIO (plantilla "Limpio", con datos reales)
// ================================================================
//
// Antes Inicio mostraba textos fijos ("0 pendientes", "Sin equipo
// activo"). Ahora lee:
//   - las asignaciones activas del usuario (su equipo);
//   - el próximo partido de ese equipo;
//   - sus invitaciones de encargado pendientes;
//   - los torneos publicados en su ciudad.
// Todo se dibuja con código (sin fotos).
// ================================================================

/// Datos que muestra Inicio. Se separa para probarla sin Firebase.
class HomeSnapshot {
  const HomeSnapshot({
    this.teamName,
    this.teamCrest,
    this.nextMatch,
    this.teams = const <String, PublicTeam>{},
    this.myTeamId,
    this.invitations = 0,
    this.tournamentsInCity = 0,
    this.city = '',
    this.loading = false,
  });

  final String? teamName;
  final PublicTeam? teamCrest;
  final TeamMatchSummary? nextMatch;
  final Map<String, PublicTeam> teams;
  final String? myTeamId;
  final int invitations;
  final int tournamentsInCity;
  final String city;
  final bool loading;

  bool get hasTeam => teamName != null;
}

/// Lee Firebase y arma [HomeSnapshot].
class HomeDashboard extends StatefulWidget {
  const HomeDashboard({
    super.key,
    this.onOpenTeams,
    this.onOpenTournaments,
  });

  final VoidCallback? onOpenTeams;
  final VoidCallback? onOpenTournaments;

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final List<StreamSubscription<dynamic>> _subs = [];
  StreamSubscription<List<TeamMatchSummary>>? _matchSub;

  List<TeamAssignment> _assignments = const [];
  List<TeamMatchSummary> _matches = const [];
  Map<String, PublicTeam> _teams = const {};
  List<PublicTournament> _tournaments = const [];
  int _invitations = 0;
  bool _loading = true;
  String? _watchedTeamId;

  @override
  void initState() {
    super.initState();

    if (Firebase.apps.isEmpty) {
      _loading = false;
      return;
    }

    final teamRepository = TeamRepository();

    _subs.add(
      teamRepository.watchActiveAssignmentsForCurrentUser().listen(
        (list) {
          setState(() {
            _assignments = list;
            _loading = false;
          });
          _watchMatches();
        },
        onError: (Object _) => setState(() => _loading = false),
      ),
    );

    _subs.add(
      teamRepository.watchPendingManagerInvitationsForCurrentUser().listen(
        (list) => setState(() => _invitations = list.length),
        onError: (Object _) {},
      ),
    );

    final publicTeams = PublicTeamRepository();
    _subs.add(
      publicTeams.watchAllTeams().listen(
        (list) => setState(() => _teams = publicTeams.mapById(list)),
        onError: (Object _) {},
      ),
    );

    _subs.add(
      PublicTournamentRepository().watchListedTournaments().listen(
        (list) => setState(() => _tournaments = list),
        onError: (Object _) {},
      ),
    );
  }

  /// El equipo principal: el primero donde es jugador o encargado.
  TeamAssignment? get _main =>
      _assignments.isEmpty ? null : _assignments.first;

  void _watchMatches() {
    final main = _main;

    if (main?.teamId == _watchedTeamId) return;

    _matchSub?.cancel();
    _watchedTeamId = main?.teamId;

    if (main == null || main.tournamentId.isEmpty) {
      setState(() => _matches = const []);
      return;
    }

    _matchSub = TeamMatchRepository()
        .watchMatchesForTeam(
          tournamentId: main.tournamentId,
          teamId: main.teamId,
        )
        .listen(
          (list) => setState(() => _matches = list),
          onError: (Object _) {},
        );
  }

  @override
  void dispose() {
    for (final sub in _subs) {
      sub.cancel();
    }
    _matchSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: LocationController.instance,
      builder: (context, _) {
        final location = LocationController.instance.current;
        final main = _main;
        final now = DateTime.now();

        final upcoming = _matches
            .where(
              (m) =>
                  m.isScheduled &&
                  m.startsAt != null &&
                  m.startsAt!.isAfter(now.subtract(const Duration(hours: 2))),
            )
            .toList()
          ..sort((a, b) => a.startsAt!.compareTo(b.startsAt!));

        final team = main == null ? null : _teams[main.teamId];

        return HomeDashboardView(
          data: HomeSnapshot(
            loading: _loading,
            myTeamId: main?.teamId,
            teamName: main == null ? null : (team?.displayName ?? 'Mi equipo'),
            teamCrest: team,
            nextMatch: upcoming.isEmpty ? null : upcoming.first,
            teams: _teams,
            invitations: _invitations,
            city: location.city,
            tournamentsInCity: _tournaments
                .where((t) => location.matchesCity(t.city))
                .length,
          ),
          onOpenTeams: widget.onOpenTeams,
          onOpenTournaments: widget.onOpenTournaments,
        );
      },
    );
  }
}

/// Secciones de Inicio (sin Firebase).
class HomeDashboardView extends StatelessWidget {
  const HomeDashboardView({
    super.key,
    required this.data,
    this.onOpenTeams,
    this.onOpenTournaments,
  });

  final HomeSnapshot data;
  final VoidCallback? onOpenTeams;
  final VoidCallback? onOpenTournaments;

  void _openCourts(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        settings: const RouteSettings(name: '/canchas'),
        builder: (_) => const CourtsScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _NextMatchCard(data: data, onOpenTeams: onOpenTeams),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: _QuickAction(
                icon: CupertinoIcons.person_2_fill,
                label: 'Mi equipo',
                onTap: onOpenTeams,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                icon: CupertinoIcons.star_circle_fill,
                label: 'Torneos',
                onTap: onOpenTournaments,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickAction(
                icon: CupertinoIcons.location_fill,
                label: 'Canchas',
                onTap: () => _openCourts(context),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Text(
          'Tu actividad',
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 4),
        CleanRow(
          leading: const CleanIconBox(icon: CupertinoIcons.person_2_fill),
          title: data.teamName ?? 'Sin equipo todavía',
          subtitle: data.hasTeam
              ? 'Plantilla, alineación y próximos partidos'
              : 'Únete con el código o QR del encargado',
          onTap: onOpenTeams,
        ),
        CleanRow(
          leading: const CleanIconBox(
            icon: CupertinoIcons.envelope_fill,
            color: Color(0xFF1565C0),
          ),
          title: data.invitations == 0
              ? 'Sin invitaciones pendientes'
              : data.invitations == 1
                  ? '1 invitación pendiente'
                  : '${data.invitations} invitaciones pendientes',
          subtitle: 'Invitaciones para ser encargado de un equipo',
          badges: [
            if (data.invitations > 0)
              const CleanBadge(label: 'Nueva', color: Color(0xFF1565C0)),
          ],
          onTap: onOpenTeams,
        ),
        CleanRow(
          leading: const CleanIconBox(
            icon: CupertinoIcons.star_fill,
            color: Color(0xFF8A6A00),
          ),
          title: data.tournamentsInCity == 0
              ? 'Sin torneos en ${data.city}'
              : data.tournamentsInCity == 1
                  ? '1 torneo en ${data.city}'
                  : '${data.tournamentsInCity} torneos en ${data.city}',
          subtitle: 'Calendario, resultados y tabla',
          onTap: onOpenTournaments,
        ),
        CleanRow(
          leading: const CleanIconBox(icon: CupertinoIcons.map_fill),
          title: 'Canchas cerca de ${data.city}',
          subtitle: 'Mapa, sugeridas y cómo llegar',
          onTap: () => _openCourts(context),
        ),
      ],
    );
  }
}

class _NextMatchCard extends StatelessWidget {
  const _NextMatchCard({required this.data, this.onOpenTeams});

  final HomeSnapshot data;
  final VoidCallback? onOpenTeams;

  @override
  Widget build(BuildContext context) {
    final match = data.nextMatch;

    final String title;
    final String subtitle;

    if (data.loading) {
      title = 'Cargando…';
      subtitle = '';
    } else if (!data.hasTeam) {
      title = 'Aún no tienes equipo';
      subtitle = 'Únete con el código o QR que te dé el encargado.';
    } else if (match == null) {
      title = 'Sin partido programado';
      subtitle = 'Cuando el administrador asigne cancha y horario a '
          '${data.teamName}, aparecerá aquí.';
    } else {
      final rivalId = match.homeTeamId == data.myTeamId
          ? match.awayTeamId
          : match.homeTeamId;
      final rivalName = match.homeTeamId == data.myTeamId
          ? match.awayTeamName
          : match.homeTeamName;
      title = 'vs ${teamDisplayName(data.teams, rivalId, rivalName)}';
      subtitle = '${formatMatchDay(match.startsAt!)} · '
          '${formatMatchTime(match.startsAt!)}'
          '${(match.courtName ?? '').isEmpty ? '' : ' · ${match.courtName}'}';
    }

    return Material(
      color: const Color(0xFF0B3D25),
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onOpenTeams,
        child: Stack(
          children: [
            const Positioned.fill(
              child: CustomPaint(painter: _PitchLinesPainter()),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF47E582),
                          borderRadius: BorderRadius.circular(100),
                        ),
                        child: const Text(
                          'PRÓXIMO PARTIDO',
                          style: TextStyle(
                            color: Color(0xFF04341F),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      const Spacer(),
                      if (data.teamCrest != null)
                        TeamCrest(team: data.teamCrest, size: 40),
                    ],
                  ),
                  const SizedBox(height: 26),
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.85),
                        fontSize: 13,
                        height: 1.35,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Líneas de cancha tenues, dibujadas con código.
class _PitchLinesPainter extends CustomPainter {
  const _PitchLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.09)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    final w = size.width;
    final h = size.height;

    canvas.drawCircle(Offset(w * 0.86, h * 0.5), h * 0.36, paint);
    canvas.drawLine(Offset(w * 0.86, 0), Offset(w * 0.86, h), paint);
    canvas.drawRect(
      Rect.fromLTWH(w * 0.86 - h * 0.62, h * 0.16, h * 0.62, h * 0.68),
      paint,
    );
  }

  @override
  bool shouldRepaint(_PitchLinesPainter oldDelegate) => false;
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({required this.icon, required this.label, this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            children: [
              Icon(icon, color: cleanGreen),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
