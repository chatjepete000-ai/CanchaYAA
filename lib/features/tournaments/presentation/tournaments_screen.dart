import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../core/widgets/clean_ui.dart';
import '../../../core/widgets/empty_state_card.dart';
import '../../leagues/domain/league_models.dart';
import '../../location/data/location_controller.dart';
import '../../location/domain/user_location.dart';
import '../data/public_tournament_repository.dart';
import '../domain/public_tournament.dart';
import 'tournament_detail_screen.dart';

// ================================================================
// SECCIÓN TORNEOS
// ================================================================
//
// Centro de información deportiva general. Cualquier usuario
// autenticado consulta aquí los torneos publicados y, dentro de
// cada uno, calendario, resultados, tabla y equipos.
//
// Solo lectura: administrar torneos sigue en la sección Admin.
// ================================================================

class TournamentsScreen extends StatelessWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Las pruebas de widgets no inicializan Firebase.
    if (Firebase.apps.isEmpty) {
      return const TournamentsView(tournaments: <PublicTournament>[]);
    }

    return StreamBuilder<List<PublicTournament>>(
      stream: PublicTournamentRepository().watchListedTournaments(),
      builder: (context, snapshot) {
        return ListenableBuilder(
          listenable: LocationController.instance,
          builder: (context, _) => TournamentsView(
            tournaments: snapshot.data,
            error: snapshot.hasError,
            isInMyCity: (tournament) => LocationController.instance.current
                .matchesCity(tournament.city),
          ),
        );
      },
    );
  }
}

/// Filtros de la lista de torneos.
enum TournamentFilter { all, myCity, active, upcoming, finished }

extension TournamentFilterX on TournamentFilter {
  String get label {
    switch (this) {
      case TournamentFilter.all:
        return 'Todos';
      case TournamentFilter.myCity:
        return 'En tu ciudad';
      case TournamentFilter.active:
        return 'En curso';
      case TournamentFilter.upcoming:
        return 'Próximamente';
      case TournamentFilter.finished:
        return 'Finalizados';
    }
  }

  bool matches(PublicTournament t, bool inMyCity) {
    switch (this) {
      case TournamentFilter.all:
        return true;
      case TournamentFilter.myCity:
        return inMyCity;
      case TournamentFilter.active:
        return t.status == TournamentStatus.active;
      case TournamentFilter.upcoming:
        return t.status == TournamentStatus.draft ||
            t.status == TournamentStatus.registration;
      case TournamentFilter.finished:
        return t.status == TournamentStatus.finished;
    }
  }
}

/// Lista de torneos con el diseño "Limpio" (sin Firebase, para poder
/// probarla). [tournaments] null = cargando.
class TournamentsView extends StatefulWidget {
  const TournamentsView({
    super.key,
    required this.tournaments,
    this.error = false,
    this.isInMyCity,
  });

  final List<PublicTournament>? tournaments;
  final bool error;
  final bool Function(PublicTournament tournament)? isInMyCity;

  @override
  State<TournamentsView> createState() => _TournamentsViewState();
}

class _TournamentsViewState extends State<TournamentsView> {
  String _query = '';
  TournamentFilter _filter = TournamentFilter.all;

  bool _local(PublicTournament t) => widget.isInMyCity?.call(t) ?? false;

  @override
  Widget build(BuildContext context) {
    final data = widget.tournaments;

    final Widget content;

    if (widget.error) {
      content = const EmptyStateCard(
        icon: CupertinoIcons.exclamationmark_triangle,
        title: 'No se pudieron cargar los torneos',
        message: 'Revisa tu conexión e inténtalo de nuevo.',
      );
    } else if (data == null) {
      content = const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (data.isEmpty) {
      content = const EmptyStateCard(
        icon: Icons.emoji_events_outlined,
        title: 'Sin torneos registrados',
        message: 'Cuando un administrador publique un torneo, '
            'aparecerá aquí.',
      );
    } else {
      final query = normalizePlaceName(_query);

      // Los de la ciudad elegida primero; después por nombre.
      final list = data
          .where((t) => _filter.matches(t, _local(t)))
          .where(
            (t) =>
                query.isEmpty ||
                normalizePlaceName('${t.name} ${t.category} ${t.city}')
                    .contains(query),
          )
          .toList()
        ..sort((a, b) {
          final localA = _local(a), localB = _local(b);
          if (localA != localB) return localA ? -1 : 1;
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        });

      content = list.isEmpty
          ? const EmptyStateCard(
              icon: CupertinoIcons.search,
              title: 'Sin resultados',
              message: 'Prueba con otro nombre o cambia el filtro.',
            )
          : Column(
              children: [
                for (final tournament in list)
                  _TournamentRow(
                    tournament: tournament,
                    inMyCity: _local(tournament),
                  ),
              ],
            );
    }

    return ListView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        const CleanHeader(
          title: 'Torneos',
          subtitle: 'Calendario, resultados, tabla y estadísticas.',
        ),
        const SizedBox(height: 16),
        CleanSearchField(
          hint: 'Nombre, categoría o ciudad',
          onChanged: (value) => setState(() => _query = value),
        ),
        const SizedBox(height: 8),
        CleanTabs(
          labels: [for (final f in TournamentFilter.values) f.label],
          selected: _filter.index,
          onSelected: (i) =>
              setState(() => _filter = TournamentFilter.values[i]),
        ),
        const SizedBox(height: 6),
        content,
      ],
    );
  }
}

class _TournamentRow extends StatelessWidget {
  const _TournamentRow({
    required this.tournament,
    this.inMyCity = false,
  });

  final PublicTournament tournament;
  final bool inMyCity;

  @override
  Widget build(BuildContext context) {
    final details = <String>[
      tournament.format.label,
      if (tournament.category.isNotEmpty) tournament.category,
      if (tournament.city.isNotEmpty) tournament.city,
    ];

    // "Borrador" es un término administrativo; para el público se
    // muestra como "Próximamente".
    final statusLabel = tournament.status == TournamentStatus.draft
        ? 'Próximamente'
        : tournament.status.label;

    final statusColor = switch (tournament.status) {
      TournamentStatus.active => cleanGreen,
      TournamentStatus.finished => const Color(0xFF5B6B62),
      _ => const Color(0xFF1565C0),
    };

    return CleanRow(
      leading: const CleanIconBox(icon: CupertinoIcons.star_circle_fill),
      title: tournament.name,
      subtitle: details.join(' · '),
      badges: [
        CleanBadge(label: statusLabel, color: statusColor),
        if (inMyCity)
          const CleanBadge(
            label: 'En tu ciudad',
            color: Color(0xFF8A6A00),
            icon: CupertinoIcons.location_fill,
          ),
        if (tournament.season.isNotEmpty)
          CleanBadge(
            label: tournament.season,
            color: const Color(0xFF5B6B62),
          ),
      ],
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => TournamentDetailScreen(tournament: tournament),
          ),
        );
      },
    );
  }
}
