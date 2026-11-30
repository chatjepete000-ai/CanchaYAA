import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../domain/round_robin_generator.dart';

class TournamentMatchRecord {
  const TournamentMatchRecord({
    required this.id,
    required this.tournamentId,
    required this.leagueId,
    required this.roundNumber,
    required this.matchNumber,
    required this.homeTeamId,
    required this.homeTeamName,
    required this.awayTeamId,
    required this.awayTeamName,
    required this.status,
    this.courtId,
    this.courtName,
    this.startsAt,
    this.homeScore,
    this.awayScore,
    this.resultVersion = 0,
    this.statusReason,
    this.statusNote,
  });

  final String id;

  final String tournamentId;
  final String leagueId;

  final int roundNumber;
  final int matchNumber;

  final String homeTeamId;
  final String homeTeamName;

  final String awayTeamId;
  final String awayTeamName;

  final String status;
  final String? courtId;
  final String? courtName;
  final DateTime? startsAt;

  // F08 · Resultado (null mientras no se publique).
  final int? homeScore;
  final int? awayScore;
  final int resultVersion;

  /// Motivo de la suspensión o cancelación (weather | court | other).
  final String? statusReason;
  final String? statusNote;

  bool get isCompleted => status == 'completed';

  bool get isPostponed => status == 'postponed';

  bool get isCancelled => status == 'cancelled';

  /// Se puede suspender o cancelar mientras no se haya jugado.
  bool get canChangeStatus => status == 'scheduled' || status == 'postponed';

  bool get hasResult =>
      homeScore != null && awayScore != null;

  bool get canRecordResult =>
      status == 'scheduled' && startsAt != null;

  factory TournamentMatchRecord.fromMap(
    String id,
    Map<String, dynamic> data,
  ) {
    return TournamentMatchRecord(
      id: id,
      courtId: data['courtId'] as String?,
      courtName: data['courtName'] as String?,
      startsAt: (data['startsAt'] as Timestamp?)?.toDate(),
      tournamentId:
          (data['tournamentId'] as String?)?.trim() ?? '',
      leagueId:
          (data['leagueId'] as String?)?.trim() ?? '',
      roundNumber:
          (data['roundNumber'] as num?)?.toInt() ?? 0,
      matchNumber:
          (data['matchNumber'] as num?)?.toInt() ?? 0,
      homeTeamId:
          (data['homeTeamId'] as String?)?.trim() ?? '',
      homeTeamName:
          (data['homeTeamName'] as String?)?.trim() ?? '',
      awayTeamId:
          (data['awayTeamId'] as String?)?.trim() ?? '',
      awayTeamName:
          (data['awayTeamName'] as String?)?.trim() ?? '',
      status:
          (data['status'] as String?)?.trim() ?? 'scheduled',
      homeScore: (data['homeScore'] as num?)?.toInt(),
      awayScore: (data['awayScore'] as num?)?.toInt(),
      resultVersion:
          (data['resultVersion'] as num?)?.toInt() ?? 0,
      statusReason: data['statusReason'] as String?,
      statusNote: data['statusNote'] as String?,
    );
  }
}

class TournamentScheduleRepository {
  TournamentScheduleRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>>
      get _matches =>
          _firestore.collection(
            'tournamentMatches',
          );

  Stream<List<TournamentMatchRecord>>
      watchMatchesForTournament({
    required String leagueId,
    required String tournamentId,
  }) {
    final cleanLeagueId =
        leagueId.trim();

    final cleanTournamentId =
        tournamentId.trim();

    if (cleanLeagueId.isEmpty ||
        cleanTournamentId.isEmpty) {
      return Stream<List<TournamentMatchRecord>>.value(
        const <TournamentMatchRecord>[],
      );
    }

    return _matches
        .where(
          'leagueId',
          isEqualTo: cleanLeagueId,
        )
        .where(
          'tournamentId',
          isEqualTo: cleanTournamentId,
        )
        .snapshots()
        .map(
          (snapshot) {
            final matches = snapshot.docs
                .map(
                  (doc) =>
                      TournamentMatchRecord.fromMap(
                    doc.id,
                    doc.data(),
                  ),
                )
                .toList();

            matches.sort(
              (a, b) {
                final roundComparison =
                    a.roundNumber.compareTo(
                  b.roundNumber,
                );

                if (roundComparison != 0) {
                  return roundComparison;
                }

                return a.matchNumber.compareTo(
                  b.matchNumber,
                );
              },
            );

            return matches;
          },
        );
  }

  Future<List<TournamentMatchRecord>>
      getMatchesForTournament({
    required String leagueId,
    required String tournamentId,
  }) async {
    final cleanLeagueId =
        leagueId.trim();

    final cleanTournamentId =
        tournamentId.trim();

    if (cleanLeagueId.isEmpty ||
        cleanTournamentId.isEmpty) {
      return const <TournamentMatchRecord>[];
    }

    final snapshot = await _matches
        .where(
          'leagueId',
          isEqualTo: cleanLeagueId,
        )
        .where(
          'tournamentId',
          isEqualTo: cleanTournamentId,
        )
        .get();

    final matches = snapshot.docs
        .map(
          (doc) =>
              TournamentMatchRecord.fromMap(
            doc.id,
            doc.data(),
          ),
        )
        .toList();

    matches.sort(
      (a, b) {
        final roundComparison =
            a.roundNumber.compareTo(
          b.roundNumber,
        );

        if (roundComparison != 0) {
          return roundComparison;
        }

        return a.matchNumber.compareTo(
          b.matchNumber,
        );
      },
    );

    return matches;
  }

  Future<void> saveSchedule({
    required String leagueId,
    required String tournamentId,
    required RoundRobinSchedule schedule,
  }) async {
    final user =
        _auth.currentUser;

    if (user == null) {
      throw StateError(
        'Debes iniciar sesión para guardar el calendario.',
      );
    }

    final cleanLeagueId =
        leagueId.trim();

    final cleanTournamentId =
        tournamentId.trim();

    if (cleanLeagueId.isEmpty) {
      throw ArgumentError(
        'La liga no es válida.',
      );
    }

    if (cleanTournamentId.isEmpty) {
      throw ArgumentError(
        'El torneo no es válido.',
      );
    }

    if (!schedule.isComplete) {
      throw StateError(
        'El calendario no es válido y no puede guardarse.',
      );
    }

    final existing =
        await getMatchesForTournament(
      leagueId:
          cleanLeagueId,
      tournamentId:
          cleanTournamentId,
    );

    if (existing.isNotEmpty) {
      throw StateError(
        'Este torneo ya tiene un calendario guardado.',
      );
    }

    final batch =
        _firestore.batch();

    for (final round in schedule.rounds) {
      for (final match in round.matches) {
        final documentId =
            '${cleanTournamentId}_'
            'R${round.number}_'
            'M${match.matchNumber}';

        final ref =
            _matches.doc(
          documentId,
        );

        batch.set(
          ref,
          <String, dynamic>{
            'tournamentId':
                cleanTournamentId,
            'leagueId':
                cleanLeagueId,
            'roundNumber':
                round.number,
            'matchNumber':
                match.matchNumber,
            'homeTeamId':
                match.homeTeam.id,
            'homeTeamName':
                match.homeTeam.name,
            'awayTeamId':
                match.awayTeam.id,
            'awayTeamName':
                match.awayTeam.name,
            'status':
                'scheduled',
            'homeScore':
                null,
            'awayScore':
                null,
            'createdByUserId':
                user.uid,
            'createdAt':
                FieldValue.serverTimestamp(),
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      }
    }

    await batch.commit();
  }

  Future<void> replaceSchedule({
    required String leagueId,
    required String tournamentId,
    required RoundRobinSchedule schedule,
  }) async {
    final user =
        _auth.currentUser;

    if (user == null) {
      throw StateError(
        'Debes iniciar sesión para regenerar el calendario.',
      );
    }

    final cleanLeagueId =
        leagueId.trim();

    final cleanTournamentId =
        tournamentId.trim();

    if (cleanLeagueId.isEmpty ||
        cleanTournamentId.isEmpty) {
      throw ArgumentError(
        'La liga o el torneo no son válidos.',
      );
    }

    if (!schedule.isComplete) {
      throw StateError(
        'El calendario no es válido.',
      );
    }

    final existingSnapshot =
        await _matches
            .where(
              'leagueId',
              isEqualTo: cleanLeagueId,
            )
            .where(
              'tournamentId',
              isEqualTo:
                  cleanTournamentId,
            )
            .get();

    // F08: los partidos con resultado forman parte del historial y
    // firestore.rules no permite borrarlos.
    final hasResults = existingSnapshot.docs.any(
      (doc) => doc.data()['status'] == 'completed',
    );

    if (hasResults) {
      throw StateError(
        'No se puede regenerar el calendario porque ya hay '
        'partidos con resultado.',
      );
    }

    final batch =
        _firestore.batch();

    // Eventos (goles, tarjetas) de los partidos que se van a borrar.
    final oldEvents = await _firestore
        .collection('matchEvents')
        .where('tournamentId', isEqualTo: cleanTournamentId)
        .get();

    for (final event in oldEvents.docs) {
      batch.delete(event.reference);
    }

    for (final doc
        in existingSnapshot.docs) {
      final bookingId = doc.data()['bookingId'] as String?;
      if (bookingId != null) {
        batch.delete(_firestore.collection('courtBookings').doc(bookingId));
        final startsAt = doc.data()['startsAt'] as Timestamp;
        for (final key in ['homeTeamId', 'awayTeamId']) {
          batch.delete(_firestore.collection('teamBookings').doc(
            '${doc.data()[key]}_${startsAt.millisecondsSinceEpoch}'));
        }
      }
      batch.delete(
        doc.reference,
      );
    }

    for (final round in schedule.rounds) {
      for (final match in round.matches) {
        final documentId =
            '${cleanTournamentId}_'
            'R${round.number}_'
            'M${match.matchNumber}';

        final ref =
            _matches.doc(
          documentId,
        );

        batch.set(
          ref,
          <String, dynamic>{
            'tournamentId':
                cleanTournamentId,
            'leagueId':
                cleanLeagueId,
            'roundNumber':
                round.number,
            'matchNumber':
                match.matchNumber,
            'homeTeamId':
                match.homeTeam.id,
            'homeTeamName':
                match.homeTeam.name,
            'awayTeamId':
                match.awayTeam.id,
            'awayTeamName':
                match.awayTeam.name,
            'status':
                'scheduled',
            'homeScore':
                null,
            'awayScore':
                null,
            'createdByUserId':
                user.uid,
            'createdAt':
                FieldValue.serverTimestamp(),
            'updatedAt':
                FieldValue.serverTimestamp(),
          },
        );
      }
    }

    await batch.commit();
  }
}
