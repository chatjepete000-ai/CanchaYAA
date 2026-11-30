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
