import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/match_event.dart';
import 'tournament_schedule_repository.dart';

/// Jugador que el administrador puede elegir al capturar un evento.
class EventPlayerOption {
  const EventPlayerOption({required this.userId, required this.name});

  final String userId;
  final String name;
}

class MatchEventRepository {
  MatchEventRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _firestoreOverride = firestore,
        _authOverride = auth;

  final FirebaseFirestore? _firestoreOverride;
  final FirebaseAuth? _authOverride;

  // Se resuelven al usarse (permite crear el repositorio en pruebas).
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;

  CollectionReference<Map<String, dynamic>> get _events =>
      _firestore.collection('matchEvents');

  Stream<List<MatchEvent>> watchForMatch(String matchId) {
    return _events.where('matchId', isEqualTo: matchId).snapshots().map(
          (snapshot) => sortEvents(
            snapshot.docs
                .map((doc) => MatchEvent.fromMap(doc.id, doc.data()))
                .whereType<MatchEvent>(),
          ),
        );
  }

  Stream<List<MatchEvent>> watchForTournament(String tournamentId) {
    return _events
        .where('tournamentId', isEqualTo: tournamentId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => MatchEvent.fromMap(doc.id, doc.data()))
              .whereType<MatchEvent>()
              .toList(),
        );
  }

  /// Jugadores activos del equipo (el administrador de la liga puede
  /// leer las asignaciones de su liga).
  Future<List<EventPlayerOption>> rosterFor({
    required String teamId,
    required String leagueId,
  }) async {
    try {
      final snapshot = await _firestore
          .collection('teamAssignments')
          .where('teamId', isEqualTo: teamId)
          .where('leagueId', isEqualTo: leagueId)
          .get();

      final players = <String, EventPlayerOption>{};

      for (final doc in snapshot.docs) {
        final data = doc.data();
        if (data['status'] != 'active' || data['role'] != 'player') continue;

        final uid = (data['userId'] as String?) ?? '';
        final name = ((data['userDisplayName'] as String?) ?? '').trim();
        if (uid.isEmpty || name.isEmpty) continue;

        players[uid] = EventPlayerOption(userId: uid, name: name);
      }

      return players.values.toList()
        ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    } catch (_) {
      // Sin permiso o sin conexión: se escribe el nombre a mano.
      return const <EventPlayerOption>[];
    }
  }

  Future<void> add({
    required TournamentMatchRecord match,
    required String teamId,
    required MatchEventType type,
    required int minute,
    required String playerName,
    String playerUserId = '',
    String playerInName = '',
  }) async {
    final user = _auth.currentUser;

    if (user == null) throw StateError('Debes iniciar sesión.');

    final error = validateMatchEvent(
      type: type,
      minute: minute,
      playerName: playerName,
      playerInName: playerInName,
    );

    if (error != null) throw ArgumentError(error);

    if (teamId != match.homeTeamId && teamId != match.awayTeamId) {
      throw ArgumentError('El equipo no juega este partido.');
    }

    await _events.add(<String, dynamic>{
      'tournamentId': match.tournamentId,
      'leagueId': match.leagueId,
      'matchId': match.id,
      'teamId': teamId,
      'type': type.value,
      'minute': minute,
      'playerName': playerName.trim(),
      'playerUserId': playerUserId,
      'playerInName': type == MatchEventType.sub ? playerInName.trim() : '',
      'createdByUserId': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> delete(String eventId) => _events.doc(eventId).delete();
}
