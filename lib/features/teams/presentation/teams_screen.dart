import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/team_repository.dart';
import '../domain/team_models.dart';
import 'face_photo_capture_screen.dart';
import 'player_join_screen.dart';
import 'team_lineup_screen.dart';
import 'team_manager_screen.dart';
import '../domain/team_uniform.dart';
import 'widgets/team_uniform_widgets.dart';
import 'widgets/team_match_panel.dart';

part 'teams_screen_parts.dart';

class TeamsScreen extends StatefulWidget {
  const TeamsScreen({
    super.key,
    this.onOpenTournaments,
  });

  /// Cambia a la pestaña Torneos de la barra inferior.
  final VoidCallback? onOpenTournaments;

  @override
  State<TeamsScreen> createState() => _TeamsScreenState();
}

class _TeamsScreenState extends State<TeamsScreen> {
  late final TeamRepository _repository;

  Future<void>? _syncFuture;

  @override
  void initState() {
    super.initState();

    if (Firebase.apps.isNotEmpty) {
      _repository = TeamRepository();

      _syncFuture =
          _repository.syncCurrentManagerAssignments();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (Firebase.apps.isEmpty) {
      return const _TeamsEmptyState();
    }

    return FutureBuilder<void>(
      future: _syncFuture,
      builder: (
        context,
        syncSnapshot,
      ) {
        if (syncSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        if (syncSnapshot.hasError) {
          return _SyncErrorState(
            error: syncSnapshot.error,
            onRetry: _retrySync,
          );
        }

        return _TeamsStreams(
          repository: _repository,
          onOpenTournaments:
              widget.onOpenTournaments,
        );
      },
    );
  }

  void _retrySync() {
    setState(() {
      _syncFuture =
          _repository.syncCurrentManagerAssignments();
    });
  }
}

// =============================================================
// STREAMS PRINCIPALES
// =============================================================

/// Lo único que ve un usuario que todavía no pertenece
/// a ningún equipo: el mensaje y el botón para unirse.
class NoTeamCard extends StatelessWidget {
  const NoTeamCard({
    super.key,
    required this.onJoin,
  });

  final VoidCallback onJoin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(
        20,
        28,
        20,
        22,
      ),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: colors.outlineVariant.withValues(
            alpha: 0.7,
          ),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(
              alpha: 0.04,
            ),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: colors.primaryContainer,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Icon(
              CupertinoIcons.shield_fill,
              color: colors.primary,
              size: 34,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            'Aún no perteneces a ningún equipo',
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Pídele al encargado de tu equipo el código '
            'o el QR de invitación.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium,
          ),

          const SizedBox(height: 22),

          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onJoin,
              icon: const Icon(
                CupertinoIcons.person_add_solid,
              ),
              label: const Text(
                'Unirme a un equipo',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// =============================================================
// ACCESO A TORNEOS
// =============================================================

/// Lleva a la pestaña Torneos, donde están el calendario
/// general, los resultados y la tabla.
class TournamentsShortcutCard extends StatelessWidget {
  const TournamentsShortcutCard({
    super.key,
    required this.onTap,
  });

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final colors = theme.colorScheme;

    return Material(
      color: colors.primaryContainer.withValues(
        alpha: 0.55,
      ),
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Icon(
                CupertinoIcons.calendar,
                color: colors.primary,
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Calendario, resultados y tabla',
                      style: theme.textTheme.titleSmall
                          ?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      'Ir a Torneos',
                      style: theme.textTheme.labelLarge
                          ?.copyWith(
                        color: colors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              Icon(
                CupertinoIcons.chevron_right,
                size: 16,
                color: colors.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// =============================================================
// TARJETA DE EQUIPO COMO JUGADOR
// =============================================================
