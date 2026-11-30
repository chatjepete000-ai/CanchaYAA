import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'app/app.dart';
import 'features/location/data/location_controller.dart';
import 'features/notifications/services/match_alert_service.dart';
import 'features/notifications/services/notification_service.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await _setUpCrashReports();

  NotificationService.registerBackgroundHandler();

  await NotificationService.instance.initialize();

  // F06: recordatorios de partidos y avisos en tiempo real.
  // Si falla (por ejemplo, permisos), la app sigue funcionando.
  try {
    await MatchAlertService.instance.start();
  } catch (_) {}

  // Ciudad elegida por el usuario (Inicio, Canchas y Torneos).
  LocationController.instance.start();

  runApp(const CanchaYaApp());
}

/// Reportes de errores (Firebase Crashlytics), solo en Android e iOS.
///
/// En modo de depuración se desactivan para no mezclar las pruebas del
/// equipo con los errores reales de los usuarios.
Future<void> _setUpCrashReports() async {
  final supported = !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  if (!supported) return;

  try {
    final crashlytics = FirebaseCrashlytics.instance;

    await crashlytics.setCrashlyticsCollectionEnabled(!kDebugMode);

    FlutterError.onError = crashlytics.recordFlutterFatalError;

    PlatformDispatcher.instance.onError = (error, stack) {
      crashlytics.recordError(error, stack, fatal: true);
      return true;
    };
  } catch (_) {
    // Sin Crashlytics la app funciona igual.
  }
}
