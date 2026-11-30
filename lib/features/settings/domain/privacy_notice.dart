import '../../../core/config/app_info.dart';

// ================================================================
// AVISO DE PRIVACIDAD (texto)
// ================================================================
//
// Se mantiene en un solo lugar para mostrarlo en la app. La misma
// información está en docs/PRIVACIDAD.md para publicarla como URL en
// Google Play. Si cambias uno, cambia el otro.
// ================================================================

class PrivacySection {
  const PrivacySection(this.title, this.paragraphs);

  final String title;
  final List<String> paragraphs;
}

List<PrivacySection> privacyNoticeSections() => [
      const PrivacySection('Quién es responsable', [
        '${AppInfo.responsibleName} es responsable del tratamiento de los '
            'datos personales que recaba ${AppInfo.appName}, una app para '
            'organizar ligas y torneos de fútbol amateur. Contacto: '
            '${AppInfo.privacyEmail}.',
      ]),
      const PrivacySection('Qué datos recabamos', [
        'Cuenta: nombre, correo electrónico y, si lo agregas, teléfono. '
            'Si entras con Google, recibimos tu nombre, correo y foto de Google.',
        'Foto de la cara: la que te tomas para unirte a un equipo. Se usa '
            'como foto de perfil, en la plantilla y en la alineación. El '
            'teléfono revisa que sea una cara sin enviarla a ningún servidor '
            'para analizarla; no se usa para reconocer a la persona.',
        'Ciudad preferida: la ciudad que eliges (no tu ubicación GPS).',
        'Actividad deportiva: equipos, posición, alineaciones, partidos, '
            'resultados y avisos.',
        'Dispositivo: un identificador de instalación y el token de '
            'notificaciones, para enviarte avisos.',
      ]),
      const PrivacySection('Para qué los usamos', [
        'Crear tu cuenta, unirte a equipos, mostrar calendarios, resultados '
            'y tablas, enviarte recordatorios y avisos de tus partidos, y '
            'mantener la seguridad de la app. No vendemos tus datos ni los '
            'usamos para publicidad.',
      ]),
      const PrivacySection('Quién puede verlos', [
        'Tu foto, teléfono y correo solo los ven tu equipo (jugadores y '
            'encargado) y el administrador de tu liga, según la función. '
            'Lo público para cualquier usuario con sesión es: nombre y escudo '
            'de los equipos, torneos, calendario, resultados, tabla y, si el '
            'administrador los captura, el nombre de quien anotó goles o '
            'recibió tarjetas.',
      ]),
      const PrivacySection('Servicios que usamos', [
        'Google Firebase (cuentas, base de datos y notificaciones), '
            'Cloudinary (almacenamiento de fotos y escudos) y OpenStreetMap '
            '(mapas y búsqueda de ciudades y canchas). Cada uno trata los '
            'datos según su propia política.',
      ]),
      const PrivacySection('Tus derechos (ARCO)', [
        'Puedes consultar y corregir tus datos en Perfil y Configuración. '
            'Puedes eliminar tu cuenta en Configuración → Eliminar cuenta: se '
            'borran tu perfil, tus avisos y tu cuenta, y sales de tus '
            'equipos. Los resultados de partidos ya jugados se conservan sin '
            'tus datos de contacto.',
        'Para borrar tus fotos de Cloudinary, oponerte a algún uso o '
            'cualquier otra solicitud, escribe a ${AppInfo.privacyEmail}. '
            'Respondemos en un máximo de 20 días hábiles.',
      ]),
      const PrivacySection('Menores de edad', [
        'Si eres menor de edad, usa la app con permiso de tu madre, padre '
            'o tutor.',
      ]),
      const PrivacySection('Cambios', [
        'Si cambia este aviso, lo actualizaremos aquí. Última '
            'actualización: ${AppInfo.privacyUpdatedAt}.',
      ]),
    ];
