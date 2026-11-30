import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../auth/data/google_auth_service.dart';
import '../../notifications/services/notification_service.dart';
import '../../teams/data/team_repository.dart';

// ================================================================
// ELIMINAR CUENTA (requisito de Google Play)
// ================================================================
//
// Orden pensado para no dejar la cuenta a medias:
//
// 1. Confirmar la identidad (contraseña o Google). Firebase exige
//    un inicio de sesión reciente para borrar una cuenta; se hace
//    ANTES de borrar datos.
// 2. Salir de todos los equipos: cada asignación activa pasa a
//    finished y el usuario se quita de la lista del equipo.
// 3. Quitar el dispositivo de avisos push y borrar sus avisos.
// 4. Borrar el perfil users/{uid}.
// 5. Borrar la cuenta de Firebase Authentication.
//
// Lo que queda: el historial de resultados y partidos (no tiene
// datos personales) y las fotos subidas a Cloudinary, que se
// eliminan a petición (ver el aviso de privacidad).
// ================================================================

class AccountDeletionException implements Exception {
  const AccountDeletionException(this.message);

  final String message;

  @override
  String toString() => message;
}

class AccountDeletionService {
  AccountDeletionService({
    FirebaseAuth? auth,
    FirebaseFirestore? firestore,
  })  : _authOverride = auth,
        _firestoreOverride = firestore;

  final FirebaseAuth? _authOverride;
  final FirebaseFirestore? _firestoreOverride;

  // Se resuelven al usarse, para poder crear el servicio en pruebas.
  FirebaseAuth get _auth => _authOverride ?? FirebaseAuth.instance;
  FirebaseFirestore get _firestore =>
      _firestoreOverride ?? FirebaseFirestore.instance;

  bool get usesPassword =>
      _auth.currentUser?.providerData.any(
        (provider) => provider.providerId == EmailAuthProvider.PROVIDER_ID,
      ) ==
      true;

  /// Paso 1: confirmar la identidad.
  Future<void> reauthenticate({String password = ''}) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw const AccountDeletionException('No hay una sesión activa.');
    }

    try {
      if (usesPassword) {
        final email = user.email?.trim() ?? '';

        if (password.isEmpty) {
          throw const AccountDeletionException(
            'Escribe tu contraseña para confirmar.',
          );
        }

        await user.reauthenticateWithCredential(
          EmailAuthProvider.credential(email: email, password: password),
        );
        return;
      }

      if (kIsWeb) {
        await user.reauthenticateWithPopup(GoogleAuthProvider());
        return;
      }

      await GoogleAuthService.ensureInitialized();
      final account = await GoogleSignIn.instance.authenticate();
      final token = account.authentication.idToken;

      if (token == null || token.isEmpty) {
        throw const AccountDeletionException(
          'Google no confirmó tu identidad. Inténtalo de nuevo.',
        );
      }

      await user.reauthenticateWithCredential(
        GoogleAuthProvider.credential(idToken: token),
      );
    } on FirebaseAuthException catch (error) {
      throw AccountDeletionException(_messageFor(error));
    } on GoogleSignInException {
      throw const AccountDeletionException(
        'Se canceló la confirmación con Google.',
      );
    }
  }

  /// Pasos 2 a 5. Llamar solo después de [reauthenticate].
  Future<void> deleteAccount() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw const AccountDeletionException('No hay una sesión activa.');
    }

    final uid = user.uid;

    // 2. Salir de los equipos.
    final assignments = await _firestore
        .collection('teamAssignments')
        .where('userId', isEqualTo: uid)
        .get();

    for (final doc in assignments.docs) {
      if (doc.data()['status'] != 'active') continue;

      final teamId = (doc.data()['teamId'] as String?) ?? '';

      await leaveTeamBatch(
        firestore: _firestore,
        uid: uid,
        assignmentId: doc.id,
        teamId: teamId,
      );
    }

    // 3. Dispositivo y avisos.
    try {
      await NotificationService.instance.unregisterCurrentDevice();
    } catch (error) {
      if (kDebugMode) debugPrint('Dispositivo sin quitar: $error');
    }

    final notifications = await _firestore
        .collection('notifications')
        .where('recipientUserId', isEqualTo: uid)
        .get();

    // Lotes de 400 (el máximo de Firestore es 500).
    for (var i = 0; i < notifications.docs.length; i += 400) {
      final batch = _firestore.batch();

      for (final doc in notifications.docs.skip(i).take(400)) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    }

    // 4. Perfil.
    await _firestore.collection('users').doc(uid).delete();

    // 5. Cuenta de Firebase Authentication.
    try {
      await user.delete();
    } on FirebaseAuthException catch (error) {
      throw AccountDeletionException(_messageFor(error));
    }

    if (!kIsWeb) {
      try {
        await GoogleSignIn.instance.signOut();
      } catch (_) {}
    }
  }

  static String _messageFor(FirebaseAuthException error) {
    switch (error.code) {
      case 'wrong-password':
      case 'invalid-credential':
        return 'La contraseña no es correcta.';
      case 'too-many-requests':
        return 'Demasiados intentos. Espera unos minutos.';
      case 'requires-recent-login':
        return 'Por seguridad, cierra sesión, vuelve a entrar e inténtalo otra vez.';
      case 'network-request-failed':
        return 'No hay conexión. Inténtalo de nuevo.';
      case 'user-mismatch':
        return 'Esa cuenta de Google no es la de esta sesión.';
      default:
        return 'No se pudo confirmar tu identidad (${error.code}).';
    }
  }
}
