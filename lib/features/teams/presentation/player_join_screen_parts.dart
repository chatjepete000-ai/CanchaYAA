part of 'player_join_screen.dart';

// Widgets de apoyo de la pantalla, separados para que el archivo
// principal sea más fácil de leer. Comparten la misma biblioteca,
// así que lo privado (_) sigue siendo visible entre ambos.

class _ValidAccessCard
    extends StatelessWidget {
  const _ValidAccessCard({
    required this.access,
  });

  final TeamJoinCode access;

  @override
  Widget build(
    BuildContext context,
  ) {
    final theme =
        Theme.of(context);

    final colors =
        theme.colorScheme;

    final email =
        access.invitedEmail?.trim() ?? '';

    return Container(
      padding:
          const EdgeInsets.all(
        18,
      ),
      decoration:
          BoxDecoration(
        color: colors
            .primaryContainer
            .withValues(
          alpha: 0.45,
        ),
        borderRadius:
            BorderRadius.circular(
          20,
        ),
        border:
            Border.all(
          color: colors.primary
              .withValues(
            alpha:
                0.25,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration:
                    BoxDecoration(
                  color:
                      colors.primary,
                  borderRadius:
                      BorderRadius.circular(
                    14,
                  ),
                ),
                child: Icon(
                  CupertinoIcons
                      .check_mark_circled_solid,
                  color:
                      colors.onPrimary,
                ),
              ),

              const SizedBox(
                width: 13,
              ),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Invitación válida',
                      style: theme
                          .textTheme
                          .titleMedium
                          ?.copyWith(
                            fontWeight:
                                FontWeight.w900,
                          ),
                    ),

                    const SizedBox(
                      height: 3,
                    ),

                    const Text(
                      'Acceso para unirte como jugador',
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 18,
          ),

          _AccessDetail(
            icon:
                CupertinoIcons.number,
            label:
                'Código',
            value:
                access.code,
          ),

          const SizedBox(
            height: 11,
          ),

          _AccessDetail(
            icon:
                CupertinoIcons
                    .sportscourt_fill,
            label:
                'Tipo de acceso',
            value:
                access.purpose.label,
          ),

          const SizedBox(
            height: 11,
          ),

          _AccessDetail(
            icon: access.isQrAccess
                ? CupertinoIcons.qrcode
                : CupertinoIcons
                    .envelope_fill,
            label:
                'Forma de invitación',
            value:
                access.delivery.label,
          ),

          if (email.isNotEmpty) ...[
            const SizedBox(
              height: 11,
            ),

            _AccessDetail(
              icon:
                  CupertinoIcons.mail_solid,
              label:
                  'Invitado',
              value:
                  email,
            ),
          ],
        ],
      ),
    );
  }
}

class _AccessDetail
    extends StatelessWidget {
  const _AccessDetail({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(
    BuildContext context,
  ) {
    final colors =
        Theme.of(context)
            .colorScheme;

    return Row(
      crossAxisAlignment:
          CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 19,
          color:
              colors.primary,
        ),

        const SizedBox(
          width: 10,
        ),

        Expanded(
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Theme.of(
                  context,
                )
                    .textTheme
                    .bodySmall
                    ?.copyWith(
                      fontWeight:
                          FontWeight.w700,
                    ),
              ),

              const SizedBox(
                height: 2,
              ),

              Text(
                value,
                style:
                    const TextStyle(
                  fontWeight:
                      FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MessageCard
    extends StatelessWidget {
  const _MessageCard({
    required this.message,
    required this.isError,
  });

  final String message;
  final bool isError;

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
        15,
      ),
      decoration:
          BoxDecoration(
        color: isError
            ? colors.errorContainer
            : colors.primaryContainer,
        borderRadius:
            BorderRadius.circular(
          16,
        ),
      ),
      child: Row(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [
          Icon(
            isError
                ? CupertinoIcons
                    .exclamationmark_triangle_fill
                : CupertinoIcons
                    .check_mark_circled_solid,
            color: isError
                ? colors
                    .onErrorContainer
                : colors.primary,
          ),

          const SizedBox(
            width: 11,
          ),

          Expanded(
            child: Text(
              message,
              style:
                  TextStyle(
                color: isError
                    ? colors
                        .onErrorContainer
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
