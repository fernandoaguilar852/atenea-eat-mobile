# ATENEA EAT: Publicación en App Store y Google Play

Respaldo del proceso de publicación. Estado a **2026-12-10**.

> **No guardar aquí contraseñas ni llaves.** Las contraseñas del keystore viven solo en
> `android/key.properties` (ignorado por git) y en el gestor de contraseñas de la empresa.

## 1. Identificadores

| Dato | Valor |
|---|---|
| Nombre en tienda | ATENEA EAT |
| Android `applicationId` / iOS Bundle ID | `com.hidrasoft.atenea.ateneaEatMobile` |
| Versión actual | `1.0.0+1` (en `pubspec.yaml`) |
| Apple Team ID (HIDRASOFT SAS) | `K2UDQJ88F9` |
| Renovación Apple Developer | 2027-12-09 (US$99/año) |
| Flutter | 3.41.9 (`~/development/flutter_nuevo`) |
| Xcode | 26.3 (`/Applications/Xcode-26.3.app`) |

El `applicationId` y el Bundle ID son permanentes una vez publicados: no cambiarlos. Respetar las mayúsculas exactas (`ateneaEatMobile`).

## 2. Android (Google Play)

### Firma
- Llave de subida (upload key): `~/android-keys/atenea-eat-upload.jks`, alias `upload`, RSA 2048, validez de 10000 días.
- Datos de firma en `android/key.properties` (no versionado), con este formato:
  ```
  storePassword=...
  keyPassword=...
  keyAlias=upload
  storeFile=/Users/<usuario>/android-keys/atenea-eat-upload.jks
  ```
- `android/app/build.gradle.kts` firma `release` con esa llave. Si `key.properties` no existe, usa la llave de debug (para builds locales).
- Huella SHA-256 de la llave de subida:
  `98:80:3A:12:48:97:93:E5:6E:43:62:CB:76:44:87:4D:8B:BD:B6:81:85:93:9D:CD:B2:FD:10:10:B0:E9:8F:E6`
- Se usa **Play App Signing**: Google re-firma para los usuarios y la llave de subida solo identifica a la empresa.
- **Respaldar el `.jks` y su contraseña en dos lugares seguros.** Sin ellos no se pueden subir actualizaciones sin un trámite de restablecimiento con Google.

### Generar el paquete
```bash
flutter build appbundle --release
# Resultado: build/app/outputs/bundle/release/app-release.aab
```
Copia usada para subir: `~/android-releases/atenea-eat-1.0.0+1.aab`.

Verificar la firma (sin contraseña):
```bash
keytool -printcert -jarfile build/app/outputs/bundle/release/app-release.aab
```

### Permisos Android declarados
`INTERNET`, `USE_BIOMETRIC`, `USE_FINGERPRINT`, `RECORD_AUDIO` (dictado en el chat) y `CAMERA`, más `queries` para `PROCESS_TEXT` y `RecognitionService`.
Los permisos `BLUETOOTH` y `BLUETOOTH_CONNECT` se quitaron el 2026-12-10 porque ningún código de la app los usa. Si se agrega impresión por Bluetooth, se vuelven a declarar.
La cámara se declara como **no obligatoria** (`uses-feature ... required="false"`) para que Google Play no excluya dispositivos sin cámara. La galería usa el selector del sistema, por lo que no se piden permisos de almacenamiento.

## 3. iOS (App Store)

- `DEVELOPMENT_TEAM = K2UDQJ88F9` en `ios/Runner.xcodeproj/project.pbxproj`.
- App ID `com.hidrasoft.atenea.ateneaEatMobile` registrado en el equipo HIDRASOFT SAS (lo creó Xcode al compilar; aparece con el prefijo XC y luego se renombró a "ATENEA EAT").
- El equipo necesita al menos un dispositivo registrado para generar perfiles de desarrollo (registrado a mano en Dispositivos).
- Mínimo de iOS actual: 13.0.

### Generar el paquete y subirlo
```bash
flutter build ipa --release
# Resultado: build/ios/ipa/*.ipa
```
Subir con la app **Transporter** (Mac App Store): arrastrar el `.ipa` y pulsar **Entregar**. Apple lo procesa en 5 a 30 minutos y aparece en TestFlight. Luego se elige en la ficha, sección **Build**.
Copia usada para subir: `~/ios-releases/atenea-eat-1.0.0+1.ipa`.

### Avisos conocidos al subir (no bloquean hoy)
- **90068:** deployment target 13.0. A partir de **abril de 2027** Apple exigirá iOS 15.0 o superior.
- **90725:** compilado con SDK iOS 26.2. En abril de 2027 se exigirá el SDK de iOS 27 (Xcode 27). Requiere actualizar macOS (el Mac actual con macOS 15.6.1 no pasa de Xcode 26.3).

### Permisos iOS declarados (`Info.plist`)
- `NSCameraUsageDescription`: tomar fotos de productos.
- `NSPhotoLibraryUsageDescription`: elegir imágenes de productos de la galería.
- `NSFaceIDUsageDescription`: autenticación biométrica segura.
- `NSMicrophoneUsageDescription` y `NSSpeechRecognitionUsageDescription`: dictado en el chat.
- `ITSAppUsesNonExemptEncryption = false`.

## 4. Textos de la ficha (español)

**Nombre (máx. 30):** `ATENEA EAT`

**Subtítulo (máx. 30):** `Gestión de restaurantes`

**Texto promocional (máx. 170):**
`Administra tu restaurante desde el celular: ventas, productos, insumos, proveedores y reportes de caja y costos, siempre al alcance de tu mano.`

**Descripción:**
```
ATENEA EAT es la aplicación móvil para administrar tu restaurante desde cualquier lugar.

QUÉ PUEDES HACER
• Ventas: consulta y gestiona las ventas por caja y por estado.
• Productos: administra tu carta, categorías, precios e impuestos (IVA), con fotos tomadas desde la cámara o elegidas de tu galería.
• Insumos y proveedores: controla tus insumos, tus proveedores y los movimientos de inventario.
• Alertas: recibe avisos cuando un insumo o producto está por agotarse.
• Reportes: consulta reportes de ventas, arqueo de caja y costo-beneficio.
• Resoluciones: administra las resoluciones de facturación.
• Asistente con voz: haz consultas por chat, escribiendo o dictando con el micrófono.
• Acceso seguro: inicia sesión con tu usuario y, si lo activas, con Face ID o huella.

IMPORTANTE
Esta aplicación está pensada para restaurantes que ya cuentan con una cuenta ATENEA. Tu administrador te entrega las credenciales de acceso.

Soporte: comercial@hidrasoft.com.co · https://www.hidrasoft.com.co/
```

**Palabras clave (máx. 100):**
`restaurante,punto de venta,POS,inventario,insumos,ventas,productos,proveedores,caja,reportes`

**Categoría:** Negocios · **Clasificación por edades:** 4+

## 5. Privacidad de la app (borrador a verificar)

Estas son declaraciones legales: confirmarlas con quien conozca el backend antes de enviarlas.

- **Datos de contacto** (nombre, correo del usuario): se recogen, ligados a la cuenta, para funcionalidad. Sin rastreo.
- **Contenido del usuario** (productos, **fotos de productos**, ventas, insumos, mensajes del chat): se recoge, ligado a la cuenta, para funcionalidad.
- **Identificadores** (ID de usuario): se recoge, para funcionalidad.
- **Audio:** el micrófono solo se usa para dictar mensajes. La app no almacena la grabación, y la transcripción la hace el sistema del dispositivo.
- **Cámara y fotos:** solo para fotografiar o elegir imágenes de productos. No se accede a la galería completa, solo a lo que el usuario selecciona.
- **Biometría:** Face ID y huella se validan en el dispositivo. La app no recibe esos datos.
- **Rastreo (tracking):** No, si no se usa analítica ni publicidad de terceros.
- La app no permite crear cuentas desde el móvil (las entrega el administrador), así que no aplica el requisito de eliminación de cuenta dentro de la app.

## 6. Pendientes para enviar a revisión

- [ ] URL de **política de privacidad** y de **soporte**.
- [ ] **Cuenta demo** con rol ADMIN para el revisor (no escribir la contraseña en este archivo).
- [ ] Capturas de pantalla de iPhone (tamaños que pida App Store Connect) y de Android.
- [ ] Crear la app en **Play Console**, subir el `.aab`, ficha, seguridad de los datos y clasificación de contenido.
- [ ] Agregar el build `1.0.0 (1)` a la versión 1.0 en App Store Connect y enviar a revisión.
- [ ] Antes de abril de 2027: deployment target 15.0 y compilar con Xcode 27.
- [ ] Cambiar la contraseña del keystore de subida (quedó expuesta en una conversación de trabajo): `keytool -storepasswd -keystore ~/android-keys/atenea-eat-upload.jks`.
