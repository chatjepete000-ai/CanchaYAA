# Semana 10 · Lista para la tienda, funciones pendientes y mantenimiento

Rama: `feat/canchaya-ligas-equipos`

Este bloque completa la revisión del proyecto del 30 de noviembre de 2026. Se subió por partes; cada parte tiene su propia sección.

## Parte 1 · Lista para Google Play

### Eliminar cuenta (requisito de Google Play)

**Configuración → Privacidad → Eliminar cuenta**:

1. Explica qué se borra y qué se conserva.
2. Pide escribir **ELIMINAR**.
3. Confirma la identidad: con la contraseña, o con Google si la cuenta es de Google.
4. Sale de todos los equipos. Cada asignación pasa a `finished` y el usuario se quita de la lista del equipo.
5. Quita el dispositivo de los avisos push y borra los avisos de su bandeja.
6. Borra el perfil `users/{uid}` y la cuenta de Firebase Authentication.

La identidad se confirma **antes** de borrar datos, para que la cuenta no quede a medias. Los resultados de partidos ya jugados se conservan sin datos de contacto. Las fotos en Cloudinary se borran a petición, escribiendo al correo del aviso de privacidad.

### Salir del equipo

La tarjeta del jugador en **Equipos** tiene ahora **Salir del equipo**, con confirmación.

### Aviso de privacidad

- En la app: **Configuración → Aviso de privacidad**, y el enlace "Al crear tu cuenta aceptas el Aviso de privacidad" en el registro.
- Para Google Play: `docs/PRIVACIDAD.md`. Su URL pública en GitHub sirve como política de privacidad.
- **Falta un dato del propietario:** el nombre del responsable y el correo de contacto, en `lib/core/config/app_info.dart` y en `docs/PRIVACIDAD.md`. Mientras falten, la app muestra un recuadro rojo de "Versión de prueba".

### Ícono y pantalla de carga

- Ícono propio dibujado con código (`tool/generate_app_icon.py`): fondo verde, cancha blanca y centro dorado.
- Ícono adaptativo para Android 8 en adelante, también monocromo.
- Pantalla de carga verde con el logo, incluida la de Android 12 en adelante.
- `assets/branding/app_icon_512_play.png` para la ficha de Play Store.

### Firma de publicación

`android/app/build.gradle.kts` usa `android/key.properties` si existe; si no, firma con la llave de depuración. Los pasos para crear la llave están en `docs/PUBLICAR_PLAY_STORE.md`. La llave y `key.properties` no se suben a GitHub.

### Otros

- Versión **1.0.0+1**.
- iOS: permisos de cámara y fotos en `Info.plist`, versión mínima 15.5 (la que pide ML Kit) y nombre "CanchaYA".
- `README.md` reescrito con el estado actual; `docs/SEMANA_1.md` marcado como histórico.

### Reglas nuevas

| Colección | Cambio |
|---|---|
| `users/{uid}` | El dueño puede borrar su perfil. |
| `notifications` | El destinatario puede borrar sus propios avisos. |
| `teamAssignments` | El propio usuario termina su asignación activa (`finished`) si en el mismo batch sale del equipo. |
| `teams` | Un jugador o encargado se quita a sí mismo, y a nadie más, de `playerUserIds` o `managerUserIds`. |

### Pruebas

| Prueba | Resultado |
|---|---|
| `flutter analyze` | Sin problemas |
| `flutter test` | 109 aprobadas (3 nuevas: aviso de privacidad y eliminar cuenta) |
| `firestore_account_rules_test.mjs` (nueva) | 13 casos |
| `firestore_notifications_rules_test.mjs` | 36 casos (se actualizó el de borrar avisos) |
| `flutter build apk --release` | **Compila**: `com.canchaya.cancha_ya`, versión 1.0.0, minSdk 24, targetSdk 36, etiqueta "CanchaYA" |

### Guion en el teléfono

1. Ver el ícono nuevo en el menú de apps y la pantalla de carga verde al abrir.
2. Registro: tocar el enlace del aviso de privacidad.
3. Equipos → **Salir del equipo**: el equipo desaparece y el encargado deja de verte en la plantilla.
4. Configuración → **Eliminar cuenta** con una cuenta de prueba: con la contraseña incorrecta no borra nada; con la correcta regresa al inicio de sesión y ya no puede entrar.

## Parte 2 · Uniforme, escudo en la alineación, mis partidos y ficha pública

### Uniforme

- **Administrar equipo → Uniforme** abre una hoja con:
  - colores de la **playera** y del **short y detalles** (paleta de 12 colores comunes);
  - una descripción opcional de hasta 80 caracteres.
- La playera se dibuja con código, con los colores elegidos.
- Los jugadores la ven en la tarjeta de su equipo: "Uniforme: Playera rojo, short negro".
- Campos en `teams`: `uniformDescription`, `uniformPrimaryColor` y `uniformSecondaryColor` (`#RRGGBB` o vacío). Solo los ve el equipo.
- Reglas: el encargado y el administrador lo editan. Se valida el formato del color y el largo de la descripción, y no permite tocar la plantilla al mismo tiempo.

### Escudo en la alineación exportada

La tarjeta de la alineación muestra el escudo junto al nombre del equipo, y también sale en la imagen que se comparte.

### Mis partidos resaltados en Torneos

En el detalle del torneo, en Calendario y Resultados, los partidos de los equipos del usuario tienen borde verde y la etiqueta **Tu equipo**. "Ver calendario por día" también los resalta.

### Ficha pública del equipo

En **Torneos → detalle → Equipos**, tocar un equipo abre su ficha:

- escudo grande, nombre, nombre corto y torneo;
- posición en la tabla, puntos, PJ, G, E, P, GF, GC y DG;
- racha de los últimos 5 partidos (G, E o P);
- próximos partidos y resultados.

**Decisión de privacidad:** la plantilla (nombres, fotos y correos de los jugadores) **no** se muestra en la ficha pública. Solo se usan `publicTeams`, la tabla y los partidos, que ya eran públicos.

### Pruebas

| Prueba | Resultado |
|---|---|
| `flutter test` | 115 aprobadas (6 nuevas: uniforme, ficha en 320 px, tarjeta resaltada) |
| `firestore_uniform_rules_test.mjs` (nueva) | 8 casos |
| `flutter build apk --debug` | Compila |

### Guion en el teléfono

1. Encargado: Administrar equipo → Uniforme → elegir rojo y negro → Guardar. El jugador lo ve en su tarjeta.
2. Encargado: Alineación → Exportar → la imagen lleva el escudo.
3. Jugador: Torneos → su torneo: sus partidos aparecen con "Tu equipo".
4. Torneos → Equipos → tocar un rival: se ve su ficha sin datos de los jugadores.

## Parte 3 · Eventos del partido y estadísticas

### Eventos (goles, tarjetas y cambios)

- **Administrador:** en Admin → calendario, al tocar un partido aparece **Goles, tarjetas y cambios**. Abre el resumen del partido con el botón **Agregar evento**:
  - elige el equipo y el tipo: Gol, Gol de penal, Autogol, Tarjeta amarilla, Tarjeta roja o Cambio;
  - escribe el minuto (0 a 130);
  - elige al jugador entre los de la plantilla o escribe el nombre. En un cambio, también quién entra.
- Si los goles capturados no coinciden con el marcador publicado, aparece un aviso para revisarlo.
- Un evento mal capturado se borra y se vuelve a agregar. No se editan.
- **Todos los demás:** en Torneos → detalle, tocar cualquier partido abre su resumen en solo lectura.
- **Autogol:** se anota al equipo que se beneficia, con el nombre del rival que lo hizo. No cuenta para el goleador.
- Al regenerar el calendario se borran también los eventos de los partidos eliminados.

Colección nueva `matchEvents/{id}`:

| Campo | Contenido |
|---|---|
| `tournamentId`, `leagueId`, `matchId`, `teamId` | A qué partido y equipo pertenece |
| `type` | `goal`, `penalty_goal`, `own_goal`, `yellow`, `red` o `sub` |
| `minute` | Entero de 0 a 130 |
| `playerName`, `playerUserId` | Quién anotó o recibió la tarjeta (`playerUserId` va vacío si el jugador no está en CanchaYA) |
| `playerInName` | Quién entra; solo en cambios |
| `createdByUserId`, `createdAt` | Quién lo capturó y cuándo |

Reglas: cualquier usuario con sesión los lee. Solo el administrador de la liga del partido los crea o los borra, y nadie los edita. El partido debe estar programado o finalizado, y el equipo debe ser uno de los dos que juegan.

### Estadísticas

Nueva pestaña **Estadísticas** en el detalle del torneo:

- **Goleadores:** goles y goles de penal, sin autogoles. Muestra a los 15 primeros.
- **Tarjetas:** ordenadas primero por rojas y luego por amarillas.

Se calculan con los eventos capturados. Sin eventos, la pestaña explica cómo se llenan.

### Pruebas

| Prueba | Resultado |
|---|---|
| `flutter test` | 121 aprobadas (6 nuevas: validación, goleadores, tarjetas, resumen y estadísticas en 320 px) |
| `firestore_match_events_rules_test.mjs` (nueva) | 21 casos |
| `flutter build apk --debug` | Compila |

### Guion en el teléfono

1. Administrador: capturar el resultado 2-1 y agregar dos goles de un equipo y uno del otro, una amarilla y un cambio.
2. Borrar un evento y volver a agregarlo.
3. Jugador: Torneos → detalle → tocar el partido: ve el resumen y no puede agregar nada.
4. Pestaña Estadísticas: aparecen el goleador y las tarjetas.

## Parte 4 · Desempates configurables y crear ligas desde la app

### Criterios de desempate por torneo

- **Admin → liga → torneos → ⋮ → Criterios de desempate**: el administrador elige de 1 a 4 criterios y los ordena con las flechas.
  - Diferencia de goles.
  - Goles a favor.
  - **Enfrentamiento directo:** cuenta solo los partidos entre los equipos empatados (puntos, luego diferencia y luego goles de ese mini torneo).
  - Más partidos ganados.
- Siempre se aplican primero los **puntos** y al final el **nombre**, para que el orden nunca sea al azar.
- Sin configurar, todo funciona como antes: diferencia de goles y goles a favor.
- Se guarda en `tournaments/{id}.tiebreakers` y, en el mismo batch, en `publicTournaments/{id}.tiebreakers`. La tabla de Torneos lo usa.
- Reglas: lista de 1 a 4 criterios conocidos y sin repetir. La copia pública debe ser idéntica a la del torneo.

### Crear ligas desde la app

- Un **administrador de plataforma** (perfil con `adminScope: platform` y `status: active`) ve **Crear liga** en la pestaña Admin. Escribe nombre, ciudad, organización y descripción, y queda como administrador de la liga.
- Reglas: solo el administrador de plataforma crea, y siempre con él mismo como único administrador inicial. Los nombres y textos tienen límites de largo. Editar o borrar ligas sigue siendo en la consola.

**Agregar otro administrador a una liga (consola de Firebase):**

1. Firestore → `users` → busca el documento de la persona (su UID está en Authentication).
2. Cambia `role` a `admin` y `adminScope` a `league`.
3. Firestore → `leagues/{id}` → agrega su UID al arreglo `adminUserIds`.

**Nombrar a un administrador de plataforma:** igual que lo anterior, pero con `adminScope` en `platform`. Hazlo solo con cuentas de confianza.

### Pruebas

| Prueba | Resultado |
|---|---|
| `flutter test` | 126 aprobadas (5 nuevas de desempates, incluido el enfrentamiento directo) |
| `firestore_leagues_tiebreakers_rules_test.mjs` (nueva) | 17 casos |
| `flutter build apk --debug` | Compila |

### Guion en el teléfono

1. Administrador: en un torneo con dos equipos empatados en puntos, poner **Enfrentamiento directo** primero y revisar que la tabla cambie.
2. Restablecer los criterios: vuelve el orden de siempre.
3. Con una cuenta `adminScope: platform`: Admin → Crear liga. La liga nueva aparece en la lista.

## Parte 5 · Diseño "Limpio" en Inicio, Torneos y la bandeja, y fuente Poppins

### Poppins en toda la app

- La fuente va dentro de la app, en `assets/fonts/poppins/` (6 pesos y la licencia OFL), así que funciona sin internet.
- `AppTheme.light()` y `AppTheme.dark()` usan `fontFamily: 'Poppins'`.

### Componentes compartidos

`lib/core/widgets/clean_ui.dart` reúne los componentes de la plantilla elegida, para que todas las pantallas se vean igual en modo claro y oscuro:

- `CleanHeader`, `CleanSearchField` y `CleanTabs` (pestañas subrayadas);
- `CleanBadge` (etiquetas suaves);
- `CleanRow` (fila con línea inferior) y `CleanIconBox`.

### Torneos

- Título grande, buscador por nombre, categoría o ciudad, y pestañas **Todos · En tu ciudad · En curso · Próximamente · Finalizados**.
- Filas con estado de colores (En curso, Inscripciones, Finalizado…), la etiqueta "En tu ciudad" y la temporada.

### Bandeja de avisos

- Título "Avisos", resumen en un recuadro suave, y filas planas separadas por línea.
- Pestañas para filtrar: **Todos · Sin leer · Partidos · Resultados**.

### Inicio (además del diseño: ahora muestra datos reales)

En la revisión se encontró que Inicio mostraba textos fijos ("0 pendientes", "Sin equipo activo", "Aún no tienes partidos programados"), que la tarjeta de invitaciones decía "Después conectaremos esta tarjeta…" y que la barra de búsqueda no hacía nada. Ahora:

- **Próximo partido:** el siguiente partido programado del equipo del usuario (rival, día, hora y cancha). Si no tiene equipo, o su equipo no tiene partido, lo explica. Es una tarjeta verde con líneas de cancha dibujadas con código, sin foto.
- **Accesos rápidos:** Mi equipo y Torneos cambian de pestaña; Canchas abre el explorador.
- **Tu actividad:** su equipo, sus invitaciones pendientes (reales), los torneos de su ciudad y las canchas cercanas.
- **Buscar:** la barra abre una búsqueda de torneos, equipos y canchas, sin importar acentos ni mayúsculas. Un equipo abre su torneo; una cancha, su ficha.
- Ya no se usan las fotos `hero_match.jpg`, `map_preview.jpg`, `trofeo_dorado_estadio.png` ni `escuadra_acero_luces_verdes.png` en Inicio. Los archivos se conservan en `assets/images/home/` por si se quieren usar después.

### Pruebas

| Prueba | Resultado |
|---|---|
| `flutter test` | 129 aprobadas (3 nuevas: filtros de Torneos en 320 px, búsqueda sin acentos e Inicio sin equipo). Se actualizó la prueba de navegación al texto nuevo de Inicio. |
| Capturas de revisión | Torneos e Inicio en claro y oscuro, con Poppins real (generadas en el entorno de desarrollo; no se suben). |
| `flutter build apk --debug` | Compila |

### Guion en el teléfono

1. Revisar que toda la app use la letra Poppins.
2. Inicio: si eres jugador con un partido programado, aparece en la tarjeta verde. Tocar Mi equipo o Torneos cambia de pestaña.
3. Tocar la barra de búsqueda, escribir parte del nombre de un torneo o una cancha y abrir el resultado.
4. Torneos: probar las pestañas y el buscador.
5. Campanita: probar las pestañas Sin leer, Partidos y Resultados.

## Parte 6 · Reportes de errores, avisos con la app cerrada y archivos más pequeños

### Reportes de errores (Firebase Crashlytics)

- `firebase_crashlytics` registra los errores de Flutter y de la plataforma en Android e iOS (`lib/main.dart`).
- **Está desactivado en modo de depuración**, para no mezclar las pruebas del equipo con los errores de los usuarios. Se activa en la versión de publicación.
- Gradle: plugin `com.google.firebase.crashlytics` 3.0.6 y `google-services` actualizado a 4.4.2, que es lo que pide el plugin.
- **Lo que tienes que hacer:** en la consola de Firebase, abre Crashlytics y presiona "Habilitar". Los errores aparecen ahí unos minutos después de ocurrir.

### Avisos push con la app totalmente cerrada (lista, requiere el plan Blaze)

- `functions/src/index.ts`: la función `sendInboxPush` se ejecuta cada vez que se crea un aviso en `notifications/`. Lo envía por FCM a los teléfonos del destinatario (`users/{uid}/pushDevices`, con `enabled` en true) y borra los tokens inválidos.
  - No envía los recordatorios locales, porque el teléfono ya los programa.
  - Marca el mensaje con `source: inbox`, y la app abierta lo omite para no mostrar el aviso dos veces.
- Se comprobó que compila (TypeScript sin errores). No se pudo probar el envío real: requiere el plan Blaze y credenciales del proyecto.
- **Para activarlo** (en tu computadora):
  1. Cambia el proyecto de Firebase al plan **Blaze**. Tiene una capa gratuita amplia; conviene poner una alerta de presupuesto.
  2. Instala y compila la función: `cd functions`, luego `npm install` y luego `npm run build`.
  3. Despliégala: `firebase deploy --only functions`.
- `firebase deploy --only firestore:rules` sigue funcionando igual en el plan gratuito. Lo único que no debes correr en el plan Spark es `firebase deploy` sin `--only`.

### Archivos grandes divididos

`tool/split_widgets.py` movió los widgets privados de apoyo de 10 pantallas a archivos `*_parts.dart` (con `part of`), **sin cambiar ninguna línea de código**. Se comprobó que cada pantalla conserva exactamente las mismas líneas:

| Pantalla | Antes | Archivo principal ahora |
|---|---|---|
| `overview_screen.dart` | 2,230 | 66 (+ `overview_screen_parts.dart`) |
| `profile_screen.dart` | 2,412 | 194 |
| `teams_screen.dart` | 1,899 | 274 |
| `notification_center_screen.dart` | 1,567 | 472 |
| `team_calendar_screen.dart` | 2,113 | 506 |
| `account_settings_screen.dart` | 2,430 | 949 |
| `tournament_schedule_screen.dart` | 1,715 | 1,084 |
| `player_join_screen.dart` | 1,399 | 1,091 |
| `courts_screen.dart` | 1,647 | 1,201 |
| `team_manager_screen.dart` | 2,750 | 2,019 |

`team_manager_screen.dart` sigue grande porque casi todo está dentro de un solo `State`. Dividirlo más implica reescribir lógica, y conviene hacerlo cuando se vuelva a modificar esa pantalla.

### Pruebas finales de la semana

| Prueba | Resultado |
|---|---|
| `flutter analyze` | Sin problemas |
| `flutter test` | **129 aprobadas** |
| Reglas en el emulador (12 suites) | **256 casos aprobados** |
| `flutter build apk --release` | Compila (126 MB; para la tienda usa `flutter build appbundle`, que genera descargas más pequeñas por teléfono) |
| `tsc` de `functions/` | Sin errores |

### Lo que falta y solo puede hacer el propietario

1. Desplegar las reglas: `firebase deploy --only firestore:rules`.
2. Escribir el nombre del responsable y el correo de contacto en `lib/core/config/app_info.dart` y `docs/PRIVACIDAD.md`.
3. Probar en el teléfono con los guiones de cada parte de este documento.
4. Para publicar: crear la llave y seguir `docs/PUBLICAR_PLAY_STORE.md`.
5. Opcional: habilitar Crashlytics en la consola y pasar al plan Blaze para los avisos con la app cerrada.
