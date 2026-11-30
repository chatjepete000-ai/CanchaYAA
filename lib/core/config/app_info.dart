// ================================================================
// DATOS DE LA APP Y DEL RESPONSABLE DE LOS DATOS PERSONALES
// ================================================================
//
// IMPORTANTE (propietario): antes de publicar en Google Play,
// reemplaza los valores entre corchetes por los datos reales. Se
// usan en el aviso de privacidad de la app y en docs/PRIVACIDAD.md.
// ================================================================

class AppInfo {
  const AppInfo._();

  static const String appName = 'CanchaYA';

  /// Versión visible (debe coincidir con pubspec.yaml).
  static const String version = '1.0.0';

  /// Persona o equipo responsable de los datos personales.
  static const String responsibleName = '[Nombre del responsable]';

  /// Correo para dudas de privacidad y para pedir el borrado de fotos.
  static const String privacyEmail = '[correo de contacto]';

  /// Fecha de la última actualización del aviso.
  static const String privacyUpdatedAt = '30 de noviembre de 2026';

  /// true mientras falten datos reales (la pantalla lo avisa).
  static bool get hasPlaceholders =>
      responsibleName.startsWith('[') || privacyEmail.startsWith('[');
}
