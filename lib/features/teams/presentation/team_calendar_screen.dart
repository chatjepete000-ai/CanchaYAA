import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../courts/presentation/court_directions.dart';
import '../data/public_team_repository.dart';
import '../data/team_match_repository.dart';
import '../domain/public_team.dart';

part 'team_calendar_screen_parts.dart';

class TeamCalendarScreen extends StatefulWidget {
  const TeamCalendarScreen({
    super.key,
    this.highlightedTeamIds = const <String>{},
    this.tournamentId,
    this.title = 'Calendario',
  });

  final Set<String> highlightedTeamIds;

  /// Si se indica, solo se muestran los partidos de ese torneo
  /// (sección Torneos). Si es null se conserva el comportamiento
  /// anterior: todos los partidos.
  final String? tournamentId;

  final String title;

  @override
  State<TeamCalendarScreen> createState() =>
      _TeamCalendarScreenState();
}

class _TeamCalendarScreenState
    extends State<TeamCalendarScreen> {
  late final TeamMatchRepository _repository;

  late final PublicTeamRepository
      _publicTeamRepository;

  Timer? _clockTimer;

  late DateTime _now;

  int _selectedDayOffset = 0;

  bool _showResults = false;

  @override
  void initState() {
    super.initState();

    _repository =
        TeamMatchRepository();

    _publicTeamRepository =
        PublicTeamRepository();

    _now = DateTime.now();

    _clockTimer = Timer.periodic(
      const Duration(minutes: 1),
      (_) {
        if (!mounted) {
          return;
        }

        setState(() {
          _now = DateTime.now();
        });
      },
    );
  }

  @override
  void dispose() {
    _clockTimer?.cancel();

    super.dispose();
  }

  DateTime get _today {
    return DateTime(
      _now.year,
      _now.month,
      _now.day,
    );
  }

  DateTime get _selectedDate {
    return _today.add(
      Duration(
        days: _selectedDayOffset,
      ),
    );
  }

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    return Scaffold(
      backgroundColor:
          theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          widget.title,
        ),
      ),
      body: SafeArea(
        top: false,
        child: StreamBuilder<
            List<TeamMatchSummary>>(
          stream: widget.tournamentId == null
              ? _repository.watchAllMatches()
              : _repository.watchMatchesForTournament(
                  widget.tournamentId!,
                ),
          builder: (
            context,
            matchSnapshot,
          ) {
            if (matchSnapshot
                        .connectionState ==
                    ConnectionState.waiting &&
                !matchSnapshot.hasData) {
              return const Center(
                child:
                    CircularProgressIndicator(),
              );
            }

            if (matchSnapshot.hasError) {
              return _CalendarError(
                error:
                    matchSnapshot.error,
              );
            }

            final allMatches =
                matchSnapshot.data ??
                    const <
                        TeamMatchSummary>[];

            // ==================================================
            // INFORMACIÓN PÚBLICA DE EQUIPOS
            // ==================================================
            //
            // Aquí obtenemos:
            //
            // - shortName
            // - logoUrl
            // - name
            //
            // sin consultar los datos privados de teams.
            // ==================================================

            return StreamBuilder<
                List<PublicTeam>>(
              stream: _publicTeamRepository
                  .watchAllTeams(),
              builder: (
                context,
                publicTeamsSnapshot,
              ) {
                final publicTeams =
                    publicTeamsSnapshot.data ??
                        const <
                            PublicTeam>[];

                final teamsById =
                    _publicTeamRepository
                        .mapById(
                  publicTeams,
                );

                final visibleMatches =
                    _showResults
                        ? _resultMatches(
                            allMatches,
                          )
                        : _matchesForSelectedDay(
                            allMatches,
                          );

                return RefreshIndicator(
                  onRefresh: () async {
                    setState(() {
                      _now =
                          DateTime.now();
                    });
                  },
                  child: ListView(
                    physics:
                        const AlwaysScrollableScrollPhysics(
                      parent:
                          BouncingScrollPhysics(),
                    ),
                    padding:
                        const EdgeInsets.fromLTRB(
                      18,
                      14,
                      18,
                      32,
                    ),
                    children: [
                      // =========================================
                      // HERO
                      // =========================================

                      _CalendarHero(
                        now: _now,
                      ),

                      const SizedBox(
                        height: 20,
                      ),

                      // =========================================
                      // FILTROS
                      // =========================================

                      SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection:
                              Axis.horizontal,
                          children: [
                            for (
                              int offset =
                                  0;
                              offset < 6;
                              offset++
                            )
                              Padding(
                                padding:
                                    const EdgeInsets.only(
                                  right: 8,
                                ),
                                child:
                                    ChoiceChip(
                                  selected:
                                      !_showResults &&
                                          _selectedDayOffset ==
                                              offset,
                                  label:
                                      Text(
                                    _dayChipLabel(
                                      _today.add(
                                        Duration(
                                          days:
                                              offset,
                                        ),
                                      ),
                                      offset,
                                    ),
                                  ),
                                  onSelected:
                                      (_) {
                                    setState(
                                      () {
                                        _showResults =
                                            false;

                                        _selectedDayOffset =
                                            offset;
                                      },
                                    );
                                  },
                                ),
                              ),

                            ChoiceChip(
                              selected:
                                  _showResults,
                              avatar:
                                  const Icon(
                                CupertinoIcons
                                    .check_mark_circled,
                                size: 17,
                              ),
                              label:
                                  const Text(
                                'Resultados',
                              ),
                              onSelected:
                                  (_) {
                                setState(
                                  () {
                                    _showResults =
                                        true;
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      // =========================================
                      // TÍTULO DEL DÍA
                      // =========================================

                      _CalendarSectionHeader(
                        title: _showResults
                            ? 'Resultados'
                            : _dateSectionTitle(
                                _selectedDate,
                              ),
                        count:
                            visibleMatches
                                .length,
                        results:
                            _showResults,
                      ),

                      const SizedBox(
                        height: 12,
                      ),

                      // =========================================
                      // PARTIDOS
                      // =========================================

                      if (visibleMatches
                          .isEmpty)
                        _EmptyCalendar(
                          showingResults:
                              _showResults,
                          date:
                              _selectedDate,
                        )
                      else
                        ...visibleMatches.map(
                          (
                            match,
                          ) {
                            final highlighted =
                                widget
                                        .highlightedTeamIds
                                        .contains(
                                      match.homeTeamId,
                                    ) ||
                                    widget
                                        .highlightedTeamIds
                                        .contains(
                                      match.awayTeamId,
                                    );

                            final homeTeam =
                                teamsById[
                                    match.homeTeamId];

                            final awayTeam =
                                teamsById[
                                    match.awayTeamId];

                            return Padding(
                              padding:
                                  const EdgeInsets.only(
                                bottom: 12,
                              ),
                              child:
                                  _MatchCard(
                                match:
                                    match,
                                homeTeam:
                                    homeTeam,
                                awayTeam:
                                    awayTeam,
                                highlighted:
                                    highlighted,
                                showingResults:
                                    _showResults,
                              ),
                            );
                          },
                        ),

                      if (widget
                          .highlightedTeamIds
                          .isNotEmpty) ...[
                        const SizedBox(
                          height: 8,
                        ),

                        const _HighlightedInfo(),
                      ],
                    ],
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  List<TeamMatchSummary>
      _matchesForSelectedDay(
    List<TeamMatchSummary> matches,
  ) {
    final filtered =
        matches
            .where(
              (
                match,
              ) =>
                  match.isScheduled &&
                  match.startsAt !=
                      null &&
                  match.happensOnLocalDay(
                    _selectedDate,
                  ),
            )
            .toList();

    filtered.sort(
      (
        first,
        second,
      ) {
        final firstDate =
            first.startsAt;

        final secondDate =
            second.startsAt;

        if (firstDate == null &&
            secondDate == null) {
          return 0;
        }

        if (firstDate == null) {
          return 1;
        }

        if (secondDate == null) {
          return -1;
        }

        return firstDate.compareTo(
          secondDate,
        );
      },
    );

    return filtered;
  }

  List<TeamMatchSummary>
      _resultMatches(
    List<TeamMatchSummary> matches,
  ) {
    final filtered =
        matches
            .where(
              (
                match,
              ) =>
                  match.isCompleted &&
                  match.hasResult,
            )
            .toList();

    filtered.sort(
      (
        first,
        second,
      ) {
        final firstDate =
            first.startsAt ??
                DateTime
                    .fromMillisecondsSinceEpoch(
                  0,
                );

        final secondDate =
            second.startsAt ??
                DateTime
                    .fromMillisecondsSinceEpoch(
                  0,
                );

        return secondDate.compareTo(
          firstDate,
        );
      },
    );

    return filtered;
  }
}

// ================================================================
// HERO
// ================================================================
