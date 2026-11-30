# CanchaYA

**Tu fútbol. Tu equipo. Tu torneo.**

App móvil (Android primero) para organizar fútbol amateur: ligas, torneos, equipos, jugadores, canchas, calendario, resultados, tabla de posiciones, alineaciones y avisos. Empezó en Montemorelos, Nuevo León, y permite elegir cualquier ciudad de México.

Versión: **1.0.0** · Rama de trabajo: `feat/canchaya-ligas-equipos`

## Qué hace

| Rol | Puede |
|---|---|
| Usuario sin equipo | Ver torneos, calendario, resultados, tabla y canchas, y unirse a un equipo con código o QR (requiere una foto de su cara). |
| Jugador | Ver su próximo partido, cómo llegar, la alineación, la plantilla y recibir recordatorios y avisos. |
| Encargado | Lo anterior y administrar su equipo: invitar jugadores, nombre corto, escudo, uniforme y alineación libre con el dedo. |
| Administrador de liga | Crear torneos, registrar equipos, invitar encargados, generar el calendario, asignar cancha y horario, capturar resultados y eventos (goles, tarjetas, cambios), y suspender o cancelar partidos. |
| Administrador de plataforma | Crear ligas desde la app. |

Flujo completo: liga → torneo → equipos → encargados → jugadores → calendario → cancha y horario → resultados → tabla y estadísticas.

## Tecnologías

- **Flutter 3.47.6 / Dart 3.13.5**, con la arquitectura por funcionalidades `lib/features/<módulo>/{data, domain, presentation}`.
- **Firebase** (plan Spark): Authentication (correo y Google), Cloud Firestore, Cloud Messaging y App Installations.
- **Cloudinary**: fotos de perfil, fotos de la cara y escudos.
- **OpenStreetMap**: mapas (`flutter_map`), búsqueda de ciudades (Nominatim) y canchas sugeridas (Overpass).
- **ML Kit** (en el teléfono): revisa que la foto sea de una sola cara.
- **Notificaciones locales**: recordatorios a las 24 h, a 1 h y al inicio del partido, además de los avisos en tiempo real.

## Ejecutar

```bash
flutter pub get
flutter analyze
flutter test
flutter run
```

Para generar un APK de prueba:

```bash
flutter build apk --debug
```

Para publicar en Google Play, sigue `docs/PUBLICAR_PLAY_STORE.md`.

## Reglas de seguridad de Firestore

La seguridad no depende de ocultar botones: todo se valida en `firestore.rules`.

```bash
firebase deploy --only firestore:rules --dry-run
firebase deploy --only firestore:rules
```

Pruebas de reglas en el emulador (necesitan Node y Firebase CLI):

```bash
firebase emulators:exec --only firestore --project demo-canchaya --config firebase.emulators.json "node test/firestore_results_rules_test.mjs"
```

Hay una suite por tema en `test/firestore_*_rules_test.mjs`.

## Estructura

```text
lib/
  app/             configuración de la aplicación
  core/            tema, configuración (app_info.dart) y widgets compartidos
  features/
    auth/          inicio de sesión, registro, Google y roles
    home/          barra inferior e Inicio
    profile/       perfil y foto
    settings/      cuenta, seguridad, privacidad y eliminar cuenta
    leagues/       administración de la liga
    teams/         equipos, encargado, plantilla, alineación, uniforme, foto de cara
    tournaments/   torneos, calendario, resultados, eventos, tabla y estadísticas
    courts/        canchas, mapa, programar partido, cómo llegar
    location/      ciudad elegida
    notifications/ bandeja, avisos y recordatorios
docs/              avance por semana (SEMANA_*.md), seguridad, privacidad y publicación
functions/         función de avisos push con la app cerrada (requiere plan Blaze)
tool/              utilidades (generar el ícono)
```

## Documentación

- Avance por semana: `docs/SEMANA_*.md` (la más reciente es la de mayor número).
- Seguridad: `docs/SEGURIDAD.md`.
- Aviso de privacidad: `docs/PRIVACIDAD.md` (y en la app: Configuración → Aviso de privacidad).
- Publicar en Google Play: `docs/PUBLICAR_PLAY_STORE.md`.

## Plan universitario

El desarrollo sigue las funciones F01–F08 y las tarjetas T01–T16. Cada bloque deja su evidencia en `docs/SEMANA_*.md`: alcance, archivos, reglas, pruebas y guion de prueba en el dispositivo.
