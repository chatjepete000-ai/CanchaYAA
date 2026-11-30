part of 'tournament_schedule_screen.dart';

// Widgets de apoyo de la pantalla, separados para que el archivo
// principal sea más fácil de leer. Comparten la misma biblioteca,
// así que lo privado (_) sigue siendo visible entre ambos.

class _SummaryCard
    extends StatelessWidget {
  const _SummaryCard({
    required this.icon,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final String value;
  final String label;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colors =
        Theme.of(context)
            .colorScheme;

    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 16,
      ),
      decoration:
          BoxDecoration(
        color:
            colors.primaryContainer,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            color:
                colors.primary,
          ),
          const SizedBox(
            height: 7,
          ),
          Text(
            value,
            style: Theme.of(
              context,
            )
                .textTheme
                .titleLarge
                ?.copyWith(
                  fontWeight:
                      FontWeight
                          .w900,
                ),
          ),
          const SizedBox(
            height: 2,
          ),
          Text(
            label,
            textAlign:
                TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

class _TeamTile
    extends StatelessWidget {
  const _TeamTile({
    required this.team,
  });

  final Team team;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colors =
        Theme.of(context)
            .colorScheme;

    return Container(
      padding:
          const EdgeInsets.all(
        14,
      ),
      decoration:
          BoxDecoration(
        border:
            Border.all(
          color: colors
              .outlineVariant,
        ),
        borderRadius:
            BorderRadius.circular(
          17,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration:
                BoxDecoration(
              color: colors
                  .primaryContainer,
              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),
            child:
                team.logoUrl.isEmpty
                    ? Icon(
                        CupertinoIcons
                            .shield_fill,
                        color:
                            colors.primary,
                      )
                    : ClipRRect(
                        borderRadius:
                            BorderRadius.circular(
                          14,
                        ),
                        child:
                            Image.network(
                          team.logoUrl,
                          fit:
                              BoxFit.cover,
                          errorBuilder: (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return Icon(
                              CupertinoIcons
                                  .shield_fill,
                              color:
                                  colors.primary,
                            );
                          },
                        ),
                      ),
          ),

          const SizedBox(
            width: 13,
          ),

          Expanded(
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
              children: [
                Text(
                  team.name,
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight
                            .w900,
                  ),
                ),

                const SizedBox(
                  height: 3,
                ),

                Text(
                  '${team.totalPlayers} jugadores',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          Icon(
            CupertinoIcons
                .check_mark_circled_solid,
            color:
                colors.primary,
            size: 20,
          ),
        ],
      ),
    );
  }
}

class _SavedRoundCard
    extends StatelessWidget {
  const _SavedRoundCard({
    required this.roundNumber,
    required this.matches,
    required this.byeTeam,
  });

  final int roundNumber;

  final List<TournamentMatchRecord>
      matches;

  final Team? byeTeam;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colors =
        Theme.of(context)
            .colorScheme;

    return Container(
      decoration:
          BoxDecoration(
        border:
            Border.all(
          color: colors
              .outlineVariant,
        ),
        borderRadius:
            BorderRadius.circular(
          21,
        ),
      ),
      child: Column(
        children: [
          Container(
            width:
                double.infinity,
            padding:
                const EdgeInsets.symmetric(
              horizontal: 17,
              vertical: 13,
            ),
            decoration:
                BoxDecoration(
              color: colors
                  .surfaceContainerHighest,
              borderRadius:
                  const BorderRadius.only(
                topLeft:
                    Radius.circular(
                  20,
                ),
                topRight:
                    Radius.circular(
                  20,
                ),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  CupertinoIcons
                      .calendar,
                  color:
                      colors.primary,
                  size: 20,
                ),

                const SizedBox(
                  width: 9,
                ),

                Text(
                  'Jornada $roundNumber',
                  style:
                      const TextStyle(
                    fontWeight:
                        FontWeight
                            .w900,
                    fontSize: 16,
                  ),
                ),

                const Spacer(),

                Text(
                  '${matches.length} '
                  '${matches.length == 1 ? 'partido' : 'partidos'}',
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall,
                ),
              ],
            ),
          ),

          ...matches.map(
            (match) =>
                _SavedMatchTile(
              match:
                  match,
            ),
          ),

          if (byeTeam != null)
            Container(
              width:
                  double.infinity,
              padding:
                  const EdgeInsets.fromLTRB(
                16,
                13,
                16,
                15,
              ),
              decoration:
                  BoxDecoration(
                color: colors
                    .primaryContainer
                    .withValues(
                  alpha: 0.35,
                ),
                borderRadius:
                    const BorderRadius.only(
                  bottomLeft:
                      Radius.circular(
                    20,
                  ),
                  bottomRight:
                      Radius.circular(
                    20,
                  ),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    CupertinoIcons
                        .moon_zzz_fill,
                    color:
                        colors.primary,
                    size: 20,
                  ),

                  const SizedBox(
                    width: 10,
                  ),

                  Expanded(
                    child: Text(
                      '${byeTeam!.name} descansa',
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight
                                .w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SavedMatchTile extends StatelessWidget {
  const _SavedMatchTile({required this.match});

  final TournamentMatchRecord match;

  void _openSchedule(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ScheduleCourtScreen(match: match)),
    );
  }

  void _openResult(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => MatchResultScreen(match: match)),
    );
  }

  // F08: un partido finalizado ya no se reprograma; solo se
  // consulta o corrige su resultado. Uno programado puede cambiar de
  // cancha u horario, recibir resultado, suspenderse o cancelarse.
  // Uno suspendido se reprograma o se cancela. Uno cancelado ya no
  // cambia.
  void _openEvents(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MatchEventsScreen(match: match, canEdit: true),
      ),
    );
  }

  Future<void> _showOptions(BuildContext context) async {
    if (match.isCompleted) {
      final option = await showModalBottomSheet<String>(
        context: context,
        showDragHandle: true,
        builder: (sheetContext) => SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(CupertinoIcons.sportscourt),
                title: const Text('Ver o corregir resultado'),
                onTap: () => Navigator.pop(sheetContext, 'result'),
              ),
              ListTile(
                leading: const Icon(CupertinoIcons.list_bullet),
                title: const Text('Goles, tarjetas y cambios'),
                onTap: () => Navigator.pop(sheetContext, 'events'),
              ),
            ],
          ),
        ),
      );

      if (!context.mounted) return;

      if (option == 'result') _openResult(context);
      if (option == 'events') _openEvents(context);
      return;
    }

    if (match.isCancelled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${matchStatusDetail(status: match.status, reason: match.statusReason, note: match.statusNote)}. '
            'Un partido cancelado ya no se puede modificar.',
          ),
        ),
      );
      return;
    }

    final option = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.edit_calendar_outlined),
              title: Text(
                match.isPostponed
                    ? 'Reprogramar cancha y horario'
                    : match.startsAt == null
                        ? 'Programar cancha y horario'
                        : 'Cambiar cancha u horario',
              ),
              onTap: () => Navigator.pop(sheetContext, 'schedule'),
            ),
            if (match.canRecordResult)
              ListTile(
                leading: const Icon(CupertinoIcons.sportscourt),
                title: const Text('Capturar resultado'),
                onTap: () => Navigator.pop(sheetContext, 'result'),
              ),
            if (match.canRecordResult)
              ListTile(
                leading: const Icon(CupertinoIcons.list_bullet),
                title: const Text('Goles, tarjetas y cambios'),
                onTap: () => Navigator.pop(sheetContext, 'events'),
              ),
            if (!match.isPostponed)
              ListTile(
                leading: const Icon(CupertinoIcons.cloud_rain),
                title: const Text('Suspender (clima u otro motivo)'),
                subtitle: const Text('Libera la cancha; se reprograma después'),
                onTap: () => Navigator.pop(sheetContext, 'suspend'),
              ),
            ListTile(
              leading: Icon(
                CupertinoIcons.xmark_octagon,
                color: Theme.of(sheetContext).colorScheme.error,
              ),
              title: Text(
                'Cancelar partido',
                style: TextStyle(
                  color: Theme.of(sheetContext).colorScheme.error,
                ),
              ),
              subtitle: const Text('Definitivo; no cuenta en la tabla'),
              onTap: () => Navigator.pop(sheetContext, 'cancel'),
            ),
          ],
        ),
      ),
    );

    if (!context.mounted) {
      return;
    }

    switch (option) {
      case 'schedule':
        _openSchedule(context);
      case 'result':
        _openResult(context);
      case 'events':
        _openEvents(context);
      case 'suspend':
        await showMatchStatusSheet(context, match: match, cancel: false);
      case 'cancel':
        await showMatchStatusSheet(context, match: match, cancel: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String subtitle;
    final Widget trailing;

    if (match.isCompleted && match.hasResult) {
      subtitle = 'Finalizado · Toca para ver o corregir';
      trailing = Text(
        '${match.homeScore} - ${match.awayScore}',
        style: const TextStyle(
          fontWeight: FontWeight.w900,
          fontSize: 18,
        ),
      );
    } else if (match.isPostponed) {
      subtitle =
          '${matchStatusDetail(status: match.status, reason: match.statusReason, note: match.statusNote)}'
          '\nToca para reprogramar o cancelar';
      trailing = const Icon(CupertinoIcons.cloud_rain);
    } else if (match.isCancelled) {
      subtitle = matchStatusDetail(
        status: match.status,
        reason: match.statusReason,
        note: match.statusNote,
      );
      trailing = const Icon(CupertinoIcons.xmark_octagon);
    } else if (match.startsAt == null) {
      subtitle = 'Sin cancha ni horario · Toca para programar';
      trailing = const Icon(Icons.edit_calendar_outlined);
    } else {
      subtitle =
          '${match.courtName ?? "Cancha"}\n${formatCourtDate(match.startsAt!)}';
      trailing = const Icon(Icons.more_horiz);
    }

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      title: Text(
        '${match.homeTeamName} vs ${match.awayTeamName}',
        style: const TextStyle(fontWeight: FontWeight.w800),
      ),
      subtitle: Text(subtitle),
      trailing: trailing,
      onTap: () => _showOptions(context),
    );
  }
}

class _ErrorState
    extends StatelessWidget {
  const _ErrorState({
    required this.message,
  });

  final String message;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(
          24,
        ),
        child: Container(
          padding:
              const EdgeInsets.all(
            20,
          ),
          decoration:
              BoxDecoration(
            color: Theme.of(
              context,
            )
                .colorScheme
                .errorContainer,
            borderRadius:
                BorderRadius.circular(
              20,
            ),
          ),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment
                    .start,
            children: [
              const Icon(
                CupertinoIcons
                    .exclamationmark_triangle_fill,
              ),
              const SizedBox(
                width: 12,
              ),
              Expanded(
                child:
                    Text(
                  message,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
