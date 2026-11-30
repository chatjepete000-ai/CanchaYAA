// ================================================================
// EVENTOS DEL PARTIDO (goles, tarjetas y cambios)
// ================================================================
//
// matchEvents/{eventId}
//   tournamentId, leagueId, matchId
//   teamId          equipo al que se le anota el evento
//   type            goal | penalty_goal | own_goal | yellow | red | sub
//   minute          0 a 130
//   playerName      quién anotó / recibió la tarjeta / SALE en un cambio
//   playerUserId    uid del jugador si está en CanchaYA ('' si no)
//   playerInName    quién ENTRA (solo en cambios; '' en los demás)
//   createdByUserId, createdAt
//
// Solo el administrador de la liga los crea o borra (firestore.rules).
// Los lee cualquier usuario con sesión, como los resultados.
//
// Autogol: teamId es el equipo que SE BENEFICIA del gol y playerName
// el jugador rival que lo anotó. Así, contar goles por teamId da el
// marcador.
// ================================================================

const int maxEventMinute = 130;
const int maxEventPlayerName = 60;

enum MatchEventType { goal, penaltyGoal, ownGoal, yellow, red, sub }

extension MatchEventTypeX on MatchEventType {
  String get value {
    switch (this) {
      case MatchEventType.goal:
        return 'goal';
      case MatchEventType.penaltyGoal:
        return 'penalty_goal';
      case MatchEventType.ownGoal:
        return 'own_goal';
      case MatchEventType.yellow:
        return 'yellow';
      case MatchEventType.red:
        return 'red';
      case MatchEventType.sub:
        return 'sub';
    }
  }

  String get label {
    switch (this) {
      case MatchEventType.goal:
        return 'Gol';
      case MatchEventType.penaltyGoal:
        return 'Gol de penal';
      case MatchEventType.ownGoal:
        return 'Autogol';
      case MatchEventType.yellow:
        return 'Tarjeta amarilla';
      case MatchEventType.red:
        return 'Tarjeta roja';
      case MatchEventType.sub:
        return 'Cambio';
    }
  }

  bool get isGoal =>
      this == MatchEventType.goal ||
      this == MatchEventType.penaltyGoal ||
      this == MatchEventType.ownGoal;

  bool get isCard => this == MatchEventType.yellow || this == MatchEventType.red;

  static MatchEventType? fromValue(String? value) {
    for (final type in MatchEventType.values) {
      if (type.value == value) return type;
    }
    return null;
  }
}

class MatchEvent {
  const MatchEvent({
    required this.id,
    required this.matchId,
    required this.tournamentId,
    required this.teamId,
    required this.type,
    required this.minute,
    required this.playerName,
    this.playerUserId = '',
    this.playerInName = '',
  });

  final String id;
  final String matchId;
  final String tournamentId;
  final String teamId;
  final MatchEventType type;
  final int minute;
  final String playerName;
  final String playerUserId;
  final String playerInName;

  /// null si el documento no es válido (se ignora).
  static MatchEvent? fromMap(String id, Map<String, dynamic> data) {
    final type = MatchEventTypeX.fromValue(data['type'] as String?);
    final minute = data['minute'];

    String text(String key) {
      final value = data[key];
      return value is String ? value.trim() : '';
    }

    if (type == null || minute is! num) return null;

    return MatchEvent(
      id: id,
      matchId: text('matchId'),
      tournamentId: text('tournamentId'),
      teamId: text('teamId'),
      type: type,
      minute: minute.toInt(),
      playerName: text('playerName'),
      playerUserId: text('playerUserId'),
      playerInName: text('playerInName'),
    );
  }

  /// "23' Gol · Juan Pérez", "60' Cambio · Entra Luis, sale Juan"
  String get description {
    if (type == MatchEventType.sub) {
      return "$minute' Cambio · Entra $playerInName, sale $playerName";
    }
    return "$minute' ${type.label} · $playerName";
  }
}

/// Valida lo que captura el administrador. Devuelve el error o null.
String? validateMatchEvent({
  required MatchEventType type,
  required int? minute,
  required String playerName,
  String playerInName = '',
}) {
  if (minute == null || minute < 0 || minute > maxEventMinute) {
    return 'El minuto debe estar entre 0 y $maxEventMinute.';
  }

  final name = playerName.trim();

  if (name.isEmpty) {
    return type == MatchEventType.sub
        ? 'Escribe quién sale.'
        : 'Escribe el nombre del jugador.';
  }

  if (name.length > maxEventPlayerName) {
    return 'El nombre es muy largo.';
  }

  if (type == MatchEventType.sub) {
    final incoming = playerInName.trim();

    if (incoming.isEmpty) return 'Escribe quién entra.';
    if (incoming.length > maxEventPlayerName) return 'El nombre es muy largo.';
    if (incoming.toLowerCase() == name.toLowerCase()) {
      return 'Quien entra y quien sale no pueden ser el mismo.';
    }
  }

  return null;
}

/// Ordena por minuto (y por tipo para que el orden sea estable).
List<MatchEvent> sortEvents(Iterable<MatchEvent> events) {
  return [...events]..sort((a, b) {
      final byMinute = a.minute.compareTo(b.minute);
      if (byMinute != 0) return byMinute;
      return a.type.index.compareTo(b.type.index);
    });
}

/// Goles por equipo según los eventos.
Map<String, int> goalsByTeam(Iterable<MatchEvent> events) {
  final result = <String, int>{};
  for (final event in events) {
    if (event.type.isGoal) {
      result[event.teamId] = (result[event.teamId] ?? 0) + 1;
    }
  }
  return result;
}

// ================================================================
// ESTADÍSTICAS DEL TORNEO
// ================================================================

class PlayerStat {
  const PlayerStat({
    required this.playerName,
    required this.teamId,
    required this.goals,
    required this.yellows,
    required this.reds,
  });

  final String playerName;
  final String teamId;
  final int goals;
  final int yellows;
  final int reds;

  PlayerStat copyWith({int? goals, int? yellows, int? reds}) => PlayerStat(
        playerName: playerName,
        teamId: teamId,
        goals: goals ?? this.goals,
        yellows: yellows ?? this.yellows,
        reds: reds ?? this.reds,
      );
}

/// Clave del jugador: su uid si lo tiene; si no, nombre + equipo.
String _playerKey(MatchEvent event) => event.playerUserId.isNotEmpty
    ? 'uid:${event.playerUserId}'
    : 'name:${event.teamId}:${event.playerName.toLowerCase()}';

/// Suma goles (sin autogoles) y tarjetas por jugador.
///
/// Los autogoles no cuentan para el goleador. Los cambios no suman nada.
List<PlayerStat> playerStats(Iterable<MatchEvent> events) {
  final stats = <String, PlayerStat>{};

  for (final event in events) {
    if (event.type == MatchEventType.sub ||
        event.type == MatchEventType.ownGoal) {
      continue;
    }

    final key = _playerKey(event);
    final current = stats[key] ??
        PlayerStat(
          playerName: event.playerName,
          teamId: event.teamId,
          goals: 0,
          yellows: 0,
          reds: 0,
        );

    stats[key] = switch (event.type) {
      MatchEventType.goal ||
      MatchEventType.penaltyGoal =>
        current.copyWith(goals: current.goals + 1),
      MatchEventType.yellow => current.copyWith(yellows: current.yellows + 1),
      MatchEventType.red => current.copyWith(reds: current.reds + 1),
      _ => current,
    };
  }

  return stats.values.toList();
}

/// Goleadores: más goles primero; empate por nombre.
List<PlayerStat> topScorers(Iterable<MatchEvent> events) {
  return playerStats(events).where((s) => s.goals > 0).toList()
    ..sort((a, b) {
      final byGoals = b.goals.compareTo(a.goals);
      if (byGoals != 0) return byGoals;
      return a.playerName.toLowerCase().compareTo(b.playerName.toLowerCase());
    });
}

/// Tarjetas: más rojas primero, luego más amarillas.
List<PlayerStat> cardLeaders(Iterable<MatchEvent> events) {
  return playerStats(events).where((s) => s.yellows + s.reds > 0).toList()
    ..sort((a, b) {
      final byRed = b.reds.compareTo(a.reds);
      if (byRed != 0) return byRed;
      final byYellow = b.yellows.compareTo(a.yellows);
      if (byYellow != 0) return byYellow;
      return a.playerName.toLowerCase().compareTo(b.playerName.toLowerCase());
    });
}
