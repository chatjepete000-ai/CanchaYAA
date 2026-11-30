import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/empty_state_card.dart';
import '../../teams/data/team_match_repository.dart';
import '../data/match_event_repository.dart';
import '../data/tournament_schedule_repository.dart';
import '../domain/match_event.dart';

// ================================================================
// EVENTOS DEL PARTIDO
// ================================================================
//
// Administrador (canEdit): agrega goles, tarjetas y cambios, y borra
// los que capturó mal. Todos los demás: consultan el resumen.
// ================================================================

/// Convierte el resumen público de un partido en el registro que usa
/// esta pantalla.
TournamentMatchRecord matchRecordFromSummary(TeamMatchSummary match) {
  return TournamentMatchRecord(
    id: match.id,
    tournamentId: match.tournamentId,
    leagueId: match.leagueId,
    roundNumber: match.roundNumber,
    matchNumber: 0,
    homeTeamId: match.homeTeamId,
    homeTeamName: match.homeTeamName,
    awayTeamId: match.awayTeamId,
    awayTeamName: match.awayTeamName,
    status: match.status,
    courtId: match.courtId,
    courtName: match.courtName,
    startsAt: match.startsAt,
    homeScore: match.homeScore,
    awayScore: match.awayScore,
  );
}

class MatchEventsScreen extends StatefulWidget {
  const MatchEventsScreen({
    super.key,
    required this.match,
    this.canEdit = false,
    this.homeName,
    this.awayName,
    this.repository,
  });

  final TournamentMatchRecord match;
  final bool canEdit;

  /// Nombres cortos para mostrar (si no, los del partido).
  final String? homeName;
  final String? awayName;
  final MatchEventRepository? repository;

  @override
  State<MatchEventsScreen> createState() => _MatchEventsScreenState();
}

class _MatchEventsScreenState extends State<MatchEventsScreen> {
  late final MatchEventRepository _repository =
      widget.repository ?? MatchEventRepository();

  late final Stream<List<MatchEvent>> _events =
      _repository.watchForMatch(widget.match.id);

  String get _home => widget.homeName ?? widget.match.homeTeamName;
  String get _away => widget.awayName ?? widget.match.awayTeamName;

  Future<void> _add() async {
    final added = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _AddEventSheet(
        match: widget.match,
        homeName: _home,
        awayName: _away,
        repository: _repository,
      ),
    );

    if (added == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Evento agregado.')),
      );
    }
  }

  Future<void> _delete(MatchEvent event) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Borrar evento'),
        content: Text(event.description),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Borrar'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await _repository.delete(event.id);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo borrar el evento.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final match = widget.match;

    return Scaffold(
      appBar: AppBar(title: const Text('Resumen del partido')),
      floatingActionButton: widget.canEdit
          ? FloatingActionButton.extended(
              onPressed: _add,
              icon: const Icon(CupertinoIcons.add),
              label: const Text('Agregar evento'),
            )
          : null,
      body: StreamBuilder<List<MatchEvent>>(
        stream: _events,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Padding(
              padding: EdgeInsets.all(20),
              child: EmptyStateCard(
                icon: CupertinoIcons.exclamationmark_triangle,
                title: 'No se pudieron cargar los eventos',
                message: 'Revisa tu conexión e inténtalo de nuevo.',
              ),
            );
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final events = snapshot.data!;
          final goals = goalsByTeam(events);
          final mismatch = match.hasResult &&
              events.any((e) => e.type.isGoal) &&
              ((goals[match.homeTeamId] ?? 0) != match.homeScore ||
                  (goals[match.awayTeamId] ?? 0) != match.awayScore);

          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 12, 18, 96),
            children: [
              _Scoreboard(
                home: _home,
                away: _away,
                homeScore: match.homeScore,
                awayScore: match.awayScore,
              ),
              if (widget.canEdit && mismatch) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.errorContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Los goles capturados no coinciden con el marcador '
                    'publicado. Revisa los eventos o corrige el resultado.',
                    style: TextStyle(
                      color: theme.colorScheme.onErrorContainer,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 16),
              if (events.isEmpty)
                EmptyStateCard(
                  icon: CupertinoIcons.sportscourt,
                  title: 'Sin eventos todavía',
                  message: widget.canEdit
                      ? 'Agrega goles, tarjetas y cambios con el botón de abajo.'
                      : 'El administrador todavía no captura los goles ni '
                          'las tarjetas de este partido.',
                )
              else
                for (final event in events)
                  _EventTile(
                    event: event,
                    isHome: event.teamId == match.homeTeamId,
                    teamName:
                        event.teamId == match.homeTeamId ? _home : _away,
                    onDelete: widget.canEdit ? () => _delete(event) : null,
                  ),
            ],
          );
        },
      ),
    );
  }
}

class _Scoreboard extends StatelessWidget {
  const _Scoreboard({
    required this.home,
    required this.away,
    required this.homeScore,
    required this.awayScore,
  });

  final String home;
  final String away;
  final int? homeScore;
  final int? awayScore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final score = homeScore == null || awayScore == null
        ? 'VS'
        : '$homeScore - $awayScore';

    Widget side(String name) => Expanded(
          child: Text(
            name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          side(home),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              score,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          side(away),
        ],
      ),
    );
  }
}

class _EventTile extends StatelessWidget {
  const _EventTile({
    required this.event,
    required this.isHome,
    required this.teamName,
    this.onDelete,
  });

  final MatchEvent event;
  final bool isHome;
  final String teamName;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final Widget icon = switch (event.type) {
      MatchEventType.yellow => const _CardIcon(color: Color(0xFFF2B705)),
      MatchEventType.red => const _CardIcon(color: Color(0xFFC62828)),
      MatchEventType.sub => Icon(
          CupertinoIcons.arrow_right_arrow_left,
          size: 16,
          color: colors.primary,
        ),
      _ => Icon(
          CupertinoIcons.sportscourt_fill,
          size: 16,
          color: colors.primary,
        ),
    };

    final detail = event.type == MatchEventType.sub
        ? 'Entra ${event.playerInName} · sale ${event.playerName}'
        : event.playerName;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: SizedBox(
          width: 36,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "${event.minute}'",
                style: const TextStyle(fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 2),
              SizedBox(height: 18, child: Center(child: icon)),
            ],
          ),
        ),
        title: Text(
          detail,
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        subtitle: Text('${event.type.label} · $teamName'),
        trailing: onDelete == null
            ? null
            : IconButton(
                tooltip: 'Borrar evento',
                onPressed: onDelete,
                icon: Icon(CupertinoIcons.trash, color: colors.error),
              ),
      ),
    );
  }
}

class _CardIcon extends StatelessWidget {
  const _CardIcon({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: 16,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
  }
}

// ================================================================
// AGREGAR EVENTO (administrador)
// ================================================================

class _AddEventSheet extends StatefulWidget {
  const _AddEventSheet({
    required this.match,
    required this.homeName,
    required this.awayName,
    required this.repository,
  });

  final TournamentMatchRecord match;
  final String homeName;
  final String awayName;
  final MatchEventRepository repository;

  @override
  State<_AddEventSheet> createState() => _AddEventSheetState();
}

class _AddEventSheetState extends State<_AddEventSheet> {
  final TextEditingController _minute = TextEditingController();
  final TextEditingController _player = TextEditingController();
  final TextEditingController _playerIn = TextEditingController();

  late String _teamId = widget.match.homeTeamId;
  MatchEventType _type = MatchEventType.goal;
  String _playerUserId = '';

  final Map<String, Future<List<EventPlayerOption>>> _rosters = {};

  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _minute.dispose();
    _player.dispose();
    _playerIn.dispose();
    super.dispose();
  }

  /// En un autogol, el jugador es del equipo RIVAL.
  String get _rosterTeamId {
    if (_type != MatchEventType.ownGoal) return _teamId;
    return _teamId == widget.match.homeTeamId
        ? widget.match.awayTeamId
        : widget.match.homeTeamId;
  }

  Future<List<EventPlayerOption>> _roster(String teamId) =>
      _rosters[teamId] ??= widget.repository.rosterFor(
        teamId: teamId,
        leagueId: widget.match.leagueId,
      );

  Future<void> _save() async {
    final minute = int.tryParse(_minute.text.trim());
    final error = validateMatchEvent(
      type: _type,
      minute: minute,
      playerName: _player.text,
      playerInName: _playerIn.text,
    );

    if (error != null) {
      setState(() => _error = error);
      return;
    }

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      await widget.repository.add(
        match: widget.match,
        teamId: _teamId,
        type: _type,
        minute: minute!,
        playerName: _player.text,
        playerUserId: _type == MatchEventType.ownGoal ? '' : _playerUserId,
        playerInName: _playerIn.text,
      );

      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.toString().contains('PERMISSION_DENIED') ||
                error.toString().contains('permission-denied')
            ? 'Firestore rechazó el evento. Revisa que las reglas nuevas '
                'estén desplegadas.'
            : 'No se pudo guardar el evento.';
      });
    }
  }

  Widget _playerField({
    required TextEditingController controller,
    required String label,
    required bool linkUser,
  }) {
    return FutureBuilder<List<EventPlayerOption>>(
      future: _roster(_rosterTeamId),
      builder: (context, snapshot) {
        final roster = snapshot.data ?? const <EventPlayerOption>[];

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              enabled: !_saving,
              maxLength: maxEventPlayerName,
              onChanged: (_) {
                if (linkUser) _playerUserId = '';
              },
              decoration: InputDecoration(
                labelText: label,
                border: const OutlineInputBorder(),
                counterText: '',
              ),
            ),
            if (roster.isNotEmpty) ...[
              const SizedBox(height: 6),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final player in roster)
                    ActionChip(
                      label: Text(player.name),
                      onPressed: _saving
                          ? null
                          : () => setState(() {
                                controller.text = player.name;
                                if (linkUser) _playerUserId = player.userId;
                              }),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final match = widget.match;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        0,
        20,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Agregar evento',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
            const SizedBox(height: 12),
            SegmentedButton<String>(
              segments: [
                ButtonSegment(
                  value: match.homeTeamId,
                  label: Text(widget.homeName, overflow: TextOverflow.ellipsis),
                ),
                ButtonSegment(
                  value: match.awayTeamId,
                  label: Text(widget.awayName, overflow: TextOverflow.ellipsis),
                ),
              ],
              selected: {_teamId},
              onSelectionChanged: _saving
                  ? null
                  : (value) => setState(() {
                        _teamId = value.first;
                        _playerUserId = '';
                      }),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final type in MatchEventType.values)
                  ChoiceChip(
                    label: Text(type.label),
                    selected: _type == type,
                    onSelected: _saving
                        ? null
                        : (_) => setState(() {
                              _type = type;
                              _playerUserId = '';
                            }),
                  ),
              ],
            ),
            if (_type == MatchEventType.ownGoal) ...[
              const SizedBox(height: 8),
              Text(
                'El gol cuenta para el equipo elegido arriba. Escribe el '
                'jugador del equipo rival que lo anotó.',
                style: theme.textTheme.bodySmall,
              ),
            ],
            const SizedBox(height: 14),
            SizedBox(
              width: 120,
              child: TextField(
                controller: _minute,
                enabled: !_saving,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minuto',
                  border: OutlineInputBorder(),
                ),
              ),
            ),
            const SizedBox(height: 14),
            _playerField(
              controller: _player,
              label: _type == MatchEventType.sub ? 'Sale' : 'Jugador',
              linkUser: true,
            ),
            if (_type == MatchEventType.sub) ...[
              const SizedBox(height: 14),
              _playerField(
                controller: _playerIn,
                label: 'Entra',
                linkUser: false,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(CupertinoIcons.checkmark_alt),
                label: const Text('Guardar evento'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
