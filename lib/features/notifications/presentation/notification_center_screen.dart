import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../data/notification_repository.dart';
import '../../../core/widgets/clean_ui.dart';
import '../domain/app_notification.dart';

part 'notification_center_screen_parts.dart';

const Color _notificationGreen = Color(0xFF0E9F57);
const double _notificationMaxWidth = 720;

class NotificationCenterScreen extends StatefulWidget {
  const NotificationCenterScreen({
    super.key,
  });

  @override
  State<NotificationCenterScreen> createState() =>
      _NotificationCenterScreenState();
}

class _NotificationCenterScreenState
    extends State<NotificationCenterScreen> {
  /// Filtro de la bandeja (pestañas de la plantilla "Limpio").
  int _filter = 0;

  static const List<String> _filterLabels = <String>[
    'Todos',
    'Sin leer',
    'Partidos',
    'Resultados',
  ];

  bool _passesFilter(AppNotification notification) {
    switch (_filter) {
      case 1:
        return notification.unread;
      case 2:
        return const {
          AppNotificationType.matchCreated,
          AppNotificationType.matchUpdated,
          AppNotificationType.matchReminder,
          AppNotificationType.matchPostponed,
          AppNotificationType.matchCancelled,
        }.contains(notification.type);
      case 3:
        return notification.type == AppNotificationType.resultPublished;
      default:
        return true;
    }
  }

  final NotificationRepository _repository =
      NotificationRepository();

  bool _markingAll = false;

  Stream<List<AppNotification>> _watchNotifications() {
    try {
      return _repository.watchCurrentUserNotifications(
        maxItems: 100,
      );
    } catch (error) {
      return Stream<List<AppNotification>>.error(
        error,
      );
    }
  }

  Stream<int> _watchUnreadCount() {
    try {
      return _repository.watchUnreadCount();
    } catch (error) {
      return Stream<int>.error(
        error,
      );
    }
  }

  Future<void> _markAllAsRead() async {
    if (_markingAll) {
      return;
    }

    setState(() {
      _markingAll = true;
    });

    try {
      final updated =
          await _repository.markAllAsRead();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated == 0
                ? 'No tienes notificaciones pendientes.'
                : updated == 1
                    ? '1 notificación marcada como leída.'
                    : '$updated notificaciones marcadas como leídas.',
          ),
        ),
      );
    } on NotificationRepositoryException catch (error) {
      if (!mounted) {
        return;
      }

      _showError(
        error.message,
      );
    } catch (_) {
      if (!mounted) {
        return;
      }

      _showError(
        'No se pudieron actualizar tus notificaciones.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _markingAll = false;
        });
      }
    }
  }

  Future<void> _openNotification(
    AppNotification notification,
  ) async {
    if (notification.unread) {
      try {
        await _repository.markAsRead(
          notification.id,
        );
      } on NotificationRepositoryException catch (error) {
        if (!mounted) {
          return;
        }

        _showError(
          error.message,
        );

        return;
      } catch (_) {
        if (!mounted) {
          return;
        }

        _showError(
          'No se pudo actualizar la notificación.',
        );

        return;
      }
    }

    if (!mounted) {
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _NotificationDetailsSheet(
          notification: notification,
        );
      },
    );
  }

  void _showError(
    String message,
  ) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Avisos',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          StreamBuilder<int>(
            stream: _watchUnreadCount(),
            builder: (
              context,
              snapshot,
            ) {
              final unread =
                  snapshot.data ?? 0;

              if (unread <= 0 &&
                  !_markingAll) {
                return const SizedBox.shrink();
              }

              return Padding(
                padding: const EdgeInsets.only(
                  right: 6,
                ),
                child: TextButton.icon(
                  onPressed:
                      _markingAll || unread <= 0
                          ? null
                          : _markAllAsRead,
                  icon: _markingAll
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child:
                              CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(
                          CupertinoIcons
                              .check_mark_circled,
                          size: 18,
                        ),
                  label: const Text(
                    'Marcar todo',
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (
          context,
          constraints,
        ) {
          final width =
              constraints.maxWidth >
                      _notificationMaxWidth
                  ? _notificationMaxWidth
                  : constraints.maxWidth;

          final horizontalPadding =
              constraints.maxWidth < 380
                  ? 12.0
                  : constraints.maxWidth < 600
                      ? 16.0
                      : 22.0;

          return Center(
            child: SizedBox(
              width: width,
              child:
                  StreamBuilder<List<AppNotification>>(
                stream: _watchNotifications(),
                builder: (
                  context,
                  snapshot,
                ) {
                  if (snapshot.connectionState ==
                          ConnectionState.waiting &&
                      !snapshot.hasData) {
                    return const Center(
                      child:
                          CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return _NotificationErrorState(
                      message:
                          _readableError(
                        snapshot.error,
                      ),
                    );
                  }

                  final notifications =
                      snapshot.data ??
                          const <AppNotification>[];

                  if (notifications.isEmpty) {
                    return const _EmptyNotificationsState();
                  }

                  final groups = _groupNotifications(
                    notifications.where(_passesFilter).toList(),
                  );

                  return ListView(
                    physics:
                        const BouncingScrollPhysics(),
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      14,
                      horizontalPadding,
                      36,
                    ),
                    children: [
                      _NotificationSummaryCard(
                        notifications: notifications,
                      ),
                      const SizedBox(height: 10),
                      CleanTabs(
                        labels: _filterLabels,
                        selected: _filter,
                        onSelected: (index) => setState(() => _filter = index),
                      ),
                      const SizedBox(height: 18),
                      if (groups.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text('Nada por aquí con este filtro.'),
                          ),
                        ),

                      for (final group
                          in groups) ...[
                        _NotificationGroupTitle(
                          title:
                              group.title,
                        ),

                        const SizedBox(
                          height: 10,
                        ),

                        _NotificationGroupCard(
                          notifications:
                              group.notifications,
                          onTap:
                              _openNotification,
                        ),

                        const SizedBox(
                          height: 24,
                        ),
                      ],
                    ],
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }

  String _readableError(
    Object? error,
  ) {
    if (error is NotificationRepositoryException) {
      return error.message;
    }

    return 'No se pudieron cargar tus notificaciones.';
  }

  List<_NotificationGroup> _groupNotifications(
    List<AppNotification> notifications,
  ) {
    final today =
        <AppNotification>[];

    final yesterday =
        <AppNotification>[];

    final older =
        <AppNotification>[];

    final now =
        DateTime.now();

    final startToday =
        DateTime(
      now.year,
      now.month,
      now.day,
    );

    final startYesterday =
        startToday.subtract(
      const Duration(
        days: 1,
      ),
    );

    for (final notification
        in notifications) {
      final created =
          notification.createdAt;

      if (!created.isBefore(
        startToday,
      )) {
        today.add(
          notification,
        );

        continue;
      }

      if (!created.isBefore(
        startYesterday,
      )) {
        yesterday.add(
          notification,
        );

        continue;
      }

      older.add(
        notification,
      );
    }

    final result =
        <_NotificationGroup>[];

    if (today.isNotEmpty) {
      result.add(
        _NotificationGroup(
          title: 'HOY',
          notifications:
              today,
        ),
      );
    }

    if (yesterday.isNotEmpty) {
      result.add(
        _NotificationGroup(
          title: 'AYER',
          notifications:
              yesterday,
        ),
      );
    }

    if (older.isNotEmpty) {
      result.add(
        _NotificationGroup(
          title: 'ANTERIORES',
          notifications:
              older,
        ),
      );
    }

    return result;
  }
}
