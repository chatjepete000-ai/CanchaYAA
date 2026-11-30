part of 'team_manager_screen.dart';

// Widgets de apoyo de la pantalla, separados para que el archivo
// principal sea más fácil de leer. Comparten la misma biblioteca,
// así que lo privado (_) sigue siendo visible entre ambos.

class _TeamHeaderCard
    extends StatelessWidget {
  const _TeamHeaderCard({
    required this.team,
  });

  final Team team;

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    return Container(
      padding:
          const EdgeInsets.all(
        18,
      ),
      decoration:
          BoxDecoration(
        gradient:
            LinearGradient(
          colors: [
            theme
                .colorScheme
                .primary,
            theme
                .colorScheme
                .primary
                .withValues(
              alpha:
                  0.78,
            ),
          ],
          begin:
              Alignment.topLeft,
          end:
              Alignment.bottomRight,
        ),
        borderRadius:
            BorderRadius.circular(
          22,
        ),
      ),
      child:
          Row(
        children: [
          Container(
            width:
                68,
            height:
                68,
            decoration:
                BoxDecoration(
              color: Colors.white
                  .withValues(
                alpha:
                    0.18,
              ),
              borderRadius:
                  BorderRadius.circular(
                20,
              ),
            ),
            child:
                team.hasLogo
                    ? ClipRRect(
                        borderRadius:
                            BorderRadius.circular(
                          20,
                        ),
                        child:
                            Image.network(
                          team.logoUrl,
                          fit:
                              BoxFit.cover,
                          errorBuilder:
                              (
                            context,
                            error,
                            stackTrace,
                          ) {
                            return const Icon(
                              CupertinoIcons.shield_fill,
                              color:
                                  Colors.white,
                              size:
                                  36,
                            );
                          },
                        ),
                      )
                    : const Icon(
                        CupertinoIcons.shield_fill,
                        color:
                            Colors.white,
                        size:
                            36,
                      ),
          ),

          const SizedBox(
            width:
                16,
          ),

          Expanded(
            child:
                Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  team.displayName,
                  style: theme
                      .textTheme
                      .titleLarge
                      ?.copyWith(
                        color:
                            Colors.white,
                        fontWeight:
                            FontWeight.w900,
                      ),
                ),

                if (team.hasShortName &&
                    team.name !=
                        team.displayName) ...[
                  const SizedBox(
                    height:
                        3,
                  ),

                  Text(
                    team.name,
                    maxLines:
                        1,
                    overflow:
                        TextOverflow.ellipsis,
                    style: theme
                        .textTheme
                        .bodySmall
                        ?.copyWith(
                          color: Colors.white
                              .withValues(
                            alpha:
                                0.78,
                          ),
                        ),
                  ),
                ],

                const SizedBox(
                  height:
                      7,
                ),

                Text(
                  'Encargado activo',
                  style: theme
                      .textTheme
                      .bodyMedium
                      ?.copyWith(
                        color: Colors.white
                            .withValues(
                          alpha:
                              0.88,
                        ),
                      ),
                ),

                const SizedBox(
                  height:
                      8,
                ),

                Wrap(
                  spacing:
                      8,
                  runSpacing:
                      8,
                  children: [
                    _HeaderBadge(
                      icon:
                          CupertinoIcons.person_2_fill,
                      text:
                          '${team.totalPlayers} jugadores',
                    ),

                    _HeaderBadge(
                      icon:
                          CupertinoIcons.sportscourt_fill,
                      text:
                          team.status.label,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// ESCUDO GRANDE
// ================================================================

class _LargeTeamLogo
    extends StatelessWidget {
  const _LargeTeamLogo({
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
      width:
          118,
      height:
          118,
      padding:
          const EdgeInsets.all(
        8,
      ),
      decoration:
          BoxDecoration(
        color: colors
            .primaryContainer,
        borderRadius:
            BorderRadius.circular(
          30,
        ),
      ),
      child:
          team.hasLogo
              ? ClipRRect(
                  borderRadius:
                      BorderRadius.circular(
                    24,
                  ),
                  child:
                      Image.network(
                    team.logoUrl,
                    fit:
                        BoxFit.cover,
                    errorBuilder:
                        (
                      context,
                      error,
                      stackTrace,
                    ) {
                      return Icon(
                        CupertinoIcons.shield_fill,
                        size:
                            55,
                        color:
                            colors.primary,
                      );
                    },
                  ),
                )
              : Icon(
                  CupertinoIcons.shield_fill,
                  size:
                      55,
                  color:
                      colors.primary,
                ),
    );
  }
}

// ================================================================
// BADGE DEL HEADER
// ================================================================

class _HeaderBadge
    extends StatelessWidget {
  const _HeaderBadge({
    required this.icon,
    required this.text,
  });

  final IconData icon;

  final String text;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Container(
      padding:
          const EdgeInsets.symmetric(
        horizontal:
            10,
        vertical:
            6,
      ),
      decoration:
          BoxDecoration(
        color: Colors.white
            .withValues(
          alpha:
              0.16,
        ),
        borderRadius:
            BorderRadius.circular(
          20,
        ),
      ),
      child:
          Row(
        mainAxisSize:
            MainAxisSize.min,
        children: [
          Icon(
            icon,
            color:
                Colors.white,
            size:
                16,
          ),

          const SizedBox(
            width:
                6,
          ),

          Text(
            text,
            style:
                const TextStyle(
              color:
                  Colors.white,
              fontWeight:
                  FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// TARJETA DE ACCIÓN
// ================================================================

class _ManagerActionCard
    extends StatelessWidget {
  const _ManagerActionCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.imageUrl = '',
  });

  final IconData icon;

  final String title;

  final String subtitle;

  final VoidCallback? onTap;

  final String imageUrl;

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final hasImage =
        imageUrl.trim().isNotEmpty;

    return Card(
      elevation:
          0,
      clipBehavior:
          Clip.antiAlias,
      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
          18,
        ),
        side:
            BorderSide(
          color: theme
              .colorScheme
              .outlineVariant,
        ),
      ),
      child:
          InkWell(
        onTap:
            onTap,
        child:
            Padding(
          padding:
              const EdgeInsets.all(
            16,
          ),
          child:
              Row(
            children: [
              Container(
                width:
                    48,
                height:
                    48,
                decoration:
                    BoxDecoration(
                  color: theme
                      .colorScheme
                      .primaryContainer,
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
                child:
                    hasImage
                        ? ClipRRect(
                            borderRadius:
                                BorderRadius.circular(
                              14,
                            ),
                            child:
                                Image.network(
                              imageUrl,
                              fit:
                                  BoxFit.cover,
                              errorBuilder:
                                  (
                                context,
                                error,
                                stackTrace,
                              ) {
                                return Icon(
                                  icon,
                                  color: theme
                                      .colorScheme
                                      .onPrimaryContainer,
                                );
                              },
                            ),
                          )
                        : Icon(
                            icon,
                            color: theme
                                .colorScheme
                                .onPrimaryContainer,
                          ),
              ),

              const SizedBox(
                width:
                    14,
              ),

              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontWeight:
                                FontWeight.w900,
                          ),
                    ),

                    const SizedBox(
                      height:
                          4,
                    ),

                    Text(
                      subtitle,
                      maxLines:
                          2,
                      overflow:
                          TextOverflow.ellipsis,
                      style: theme
                          .textTheme
                          .bodyMedium
                          ?.copyWith(
                            color: theme
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width:
                    8,
              ),

              Icon(
                CupertinoIcons.chevron_right,
                color: theme
                    .colorScheme
                    .onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// OPCIÓN DE INVITACIÓN
// ================================================================

class _InvitationOption
    extends StatelessWidget {
  const _InvitationOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
    required this.onTap,
  });

  final IconData icon;

  final String title;

  final String subtitle;

  final Color color;

  final VoidCallback onTap;

  @override
  Widget build(
    BuildContext context,
  ) {
    return Card(
      elevation:
          0,
      clipBehavior:
          Clip.antiAlias,
      child:
          InkWell(
        onTap:
            onTap,
        child:
            Padding(
          padding:
              const EdgeInsets.all(
            16,
          ),
          child:
              Row(
            children: [
              Container(
                width:
                    50,
                height:
                    50,
                decoration:
                    BoxDecoration(
                  color: color
                      .withValues(
                    alpha:
                        0.12,
                  ),
                  borderRadius:
                      BorderRadius.circular(
                    15,
                  ),
                ),
                child:
                    Icon(
                  icon,
                  color:
                      color,
                  size:
                      23,
                ),
              ),

              const SizedBox(
                width:
                    14,
              ),

              Expanded(
                child:
                    Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                          const TextStyle(
                        fontWeight:
                            FontWeight.w900,
                      ),
                    ),

                    const SizedBox(
                      height:
                          4,
                    ),

                    Text(
                      subtitle,
                      style: Theme.of(
                        context,
                      )
                          .textTheme
                          .bodyMedium,
                    ),
                  ],
                ),
              ),

              const SizedBox(
                width:
                    8,
              ),

              const Icon(
                CupertinoIcons.chevron_right,
                size:
                    18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// SEGURIDAD
// ================================================================

class _SecurityInfoCard
    extends StatelessWidget {
  const _SecurityInfoCard({
    required this.team,
  });

  final Team team;

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    return Container(
      padding:
          const EdgeInsets.all(
        16,
      ),
      decoration:
          BoxDecoration(
        color: theme
            .colorScheme
            .surfaceContainerHighest,
        borderRadius:
            BorderRadius.circular(
          18,
        ),
      ),
      child:
          Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            CupertinoIcons.shield_fill,
            color: theme
                .colorScheme
                .primary,
          ),

          const SizedBox(
            width:
                12,
          ),

          Expanded(
            child:
                Text(
              'Tus permisos de encargado corresponden únicamente a '
              '"${team.name}" dentro de esta liga y torneo. '
              'No modifican tu rol global de usuario.',
              style: theme
                  .textTheme
                  .bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}
