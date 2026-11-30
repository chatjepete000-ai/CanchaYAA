# Publicar CanchaYA en Google Play

Guía paso a paso para la computadora del propietario (Windows, carpeta `C:\Proyectos\CanchaYa`).

## 1. Datos que faltan en el código

En `lib/core/config/app_info.dart` y en `docs/PRIVACIDAD.md`, reemplaza:

- `[Nombre del responsable]` por tu nombre o el del equipo del proyecto;
- `[correo de contacto]` por un correo que revises.

Mientras falten, la pantalla del aviso de privacidad muestra un recuadro rojo de "Versión de prueba".

## 2. Crear la llave de firma (una sola vez)

Google Play exige que cada versión vaya firmada con **la misma llave**. Si la pierdes, ya no podrás actualizar la app, así que guárdala en un lugar seguro y no la subas a GitHub.

En la terminal de VS Code:

```bash
keytool -genkey -v -keystore C:\Proyectos\canchaya-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Te pedirá una contraseña y algunos datos (nombre, organización, ciudad). Anota la contraseña.

> Si `keytool` no se reconoce, usa el que trae Android Studio: `"C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe"` con los mismos parámetros.

## 3. Crear `android/key.properties`

Crea el archivo `C:\Proyectos\CanchaYa\android\key.properties` con este contenido, poniendo tu contraseña:

```properties
storePassword=TU_CONTRASEÑA
keyPassword=TU_CONTRASEÑA
keyAlias=upload
storeFile=C:\\Proyectos\\canchaya-upload.jks
```

Este archivo **no se sube a GitHub**: ya está en `.gitignore`. `android/app/build.gradle.kts` lo detecta solo. Si no existe, la versión de publicación se firma con la llave de depuración, que sirve para probar pero no para Google Play.

## 4. Generar el paquete para Google Play

```bash
flutter build appbundle --release
```

El archivo queda en `build\app\outputs\bundle\release\app-release.aab`.

Para probar la versión de publicación en tu teléfono:

```bash
flutter build apk --release
```

## 5. Antes de subir

- [ ] Reglas de Firestore desplegadas (`firebase deploy --only firestore:rules`).
- [ ] En la consola de Firebase, en Configuración del proyecto → Android, agrega la huella **SHA-1** de la llave nueva para que el inicio con Google funcione en la versión de publicación. La obtienes con:

  ```bash
  keytool -list -v -keystore C:\Proyectos\canchaya-upload.jks -alias upload
  ```

  Cuando actives la "Firma de apps de Google Play", agrega también la SHA-1 que muestra Play Console.
- [ ] Ícono: `assets/branding/app_icon_512_play.png` (512 × 512) para la ficha de la tienda.
- [ ] Política de privacidad: la URL pública de `docs/PRIVACIDAD.md` en GitHub.
- [ ] Eliminación de cuenta: en el formulario de Seguridad de los datos, indica que se hace en la app (Configuración → Eliminar cuenta) y escribiendo al correo de contacto.
- [ ] Sube la versión en `pubspec.yaml` en cada publicación (`version: 1.0.1+2`, `1.0.2+3`…). El número después del `+` siempre debe aumentar.

## 6. Volver a generar el ícono

El ícono se dibuja con código. Si cambias los colores o el dibujo en `tool/generate_app_icon.py`:

```bash
python tool/generate_app_icon.py
```

Necesita Pillow (`pip install pillow`).
