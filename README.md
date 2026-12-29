# Wallet UNSAAC — release candidate 2.0

Aplicación Android de finanzas personales para la EPL-UII de Desarrollo de
Software II (UNSAAC). Arquitectura por funcionalidades, BLoC, repositorios,
Firebase Auth/Firestore, Open-Meteo y gráficas con fl_chart.

## Estado verificable

- Versión: `2.0.0+2`; paquete: `pe.edu.unsaac.wallet_unsaac`.
- Rama de trabajo: `release/2.0-rc2`; etiqueta `v2.0.0-rc2` publicada en
  `5d24cd4`. El seguimiento local de firma no mueve esa etiqueta.
- Entorno real: Flutter 3.47.5, Dart 3.13.4, Android SDK compile/target 36,
  minSdk 24; emulador Android 17/API 37.
- H1–H4 implementados; P7 aceptado por el estudiante. P8 prepara la
  configuración y el artefacto, sin publicar en Google Play.
- P7: suite 99/99, cobertura 1201/1437 = 83,58 %, integración Android demo 2/2.
  La última verificación de P8 se registra en el checklist enlazado abajo.
- AAB actual, recompilado tras P9: 56 625 582 bytes (54,00 MiB), con **clave
  propia de firma**, guardada fuera del repositorio. El certificado coincide
  con el almacén local y no es Android Debug. No se publicó la app en Play.
- Verificación del seguimiento local: 99/99, 1199/1437 líneas (83,44 %),
  script con 0 fallos y 3 avisos. Los resultados de P7/P8 anteriores son históricos.

El detalle vigente de comandos, resultado del script y artefacto está en
[checklist_publicacion.md](docs/checklist_publicacion.md).
Seguridad y mediciones: [seguridad.md](docs/seguridad.md) y
[rendimiento.md](docs/rendimiento.md).

## Inicio rápido y modos

Desde la raíz:

```bash
flutter pub get
flutter analyze
flutter test
flutter run --dart-define=USE_LIVE_WEATHER=false
```

En la pantalla de acceso, el botón «Completar credenciales demo» permite
probar sin una cuenta real. Los datos demo se guardan en memoria y se reinician
al terminar el proceso.

| Modo | Comando | Servicios |
|---|---|---|
| Demo por defecto | `flutter run` | Auth/billetera en memoria y clima HTTP. |
| Demo sin red | `flutter run --dart-define=USE_LIVE_WEATHER=false` | Auth, billetera y clima locales. |
| Firebase | `flutter run --dart-define=USE_FIREBASE=true --dart-define=USE_LIVE_WEATHER=false` | Auth/Firestore del proyecto configurado; clima local. |
| Profile reproducible | `flutter run --profile -d emulator-5554 --dart-define=USE_LIVE_WEATHER=false` | Demo local para medir sin servicios externos. |

No se activa Firebase por defecto. El bootstrap exige opciones configuradas
cuando se solicita Firebase. Las cuentas demo no se trasladan a Firebase.

## Arquitectura y estructura

Regla principal: presentación → dominio ← datos. El dominio no importa
Flutter, Firebase ni HTTP. La composición inyecta los contratos; se conserva
el uso del traductor de errores de datos desde AuthBloc del código base.

```text
lib/
  main.dart, app.dart, app_dependencies.dart, firebase_options.dart
  core/        configuración, rutas, tema y utilidades
  features/
    auth/      acceso, sesión, errores y guardián
    wallet/    movimientos, resumen, repositorios, mapper y BLoC
    weather/   cliente HTTP, errores de dominio, BLoC y tarjeta
    dashboard/ cálculo puro, filtros y gráficas
    navigation/ contenedor de pestañas
test/
  base/        30 casos originales y pruebas propias
  acceptance/  46 casos oficiales, sin modificaciones
  support/     datos deterministas
integration_test/wallet_flow_test.dart
docs/          arquitectura, bitácora, seguridad, rendimiento y checklist
tool/verificar_entrega.sh
firestore.rules, firebase.json, firestore.indexes.json
android/       manifiesto, Gradle y plantilla de firma
```

Flujos:
- AuthBloc restaura y escucha la sesión; el router reevalúa authRedirect.
- MovementsBloc mantiene una lectura activa con emit.forEach. Las escrituras
  no anuncian éxito por su cuenta; el stream confirma los resúmenes.
- Firestore deriva la ruta del UID de sesión. El mapper conserva los campos
  y utiliza el ID del documento como identificador.
- El cliente del clima distingue timeout, HTTP, conexión, formato y otros
  fallos. El botón de reintento repite el flujo de carga.
- DashboardCalculator aplica filtros inclusivos por día, agrupa categorías
  y saldos por año/mes. Los widgets solo representan esos resultados.

Mapa original y decisiones: [ARQUITECTURA.md](docs/ARQUITECTURA.md).

## Verificación

```bash
flutter analyze
flutter test
flutter test --coverage
bash tool/verificar_entrega.sh --coverage
flutter test integration_test/wallet_flow_test.dart -d emulator-5554 --dart-define=USE_LIVE_WEATHER=false
```

En Windows, usar Git Bash, por ejemplo:
`& 'C:\Program Files\Git\bin\bash.exe' ./tool/verificar_entrega.sh --coverage`.

El script no omite fallos. Revisa cobertura, reglas, manifiesto, firma,
documentos y archivos sensibles. Sus avisos no prueban aceptación en Play ni
sustituyen la revisión humana. El cálculo de líneas desde LCOV no requiere
tener instalada la utilidad lcov. No se usan llamadas reales a Open-Meteo
ni credenciales reales en las pruebas automatizadas.

## Configuración de Firebase

1. Registrar la app Android con el paquete existente; habilitar correo/contraseña.
2. Crear Firestore Standard `(default)` en modo producción.
3. Ejecutar `firebase login` y
   `dart pub global run flutterfire_cli:flutterfire configure --platforms=android`
   usando FlutterFire CLI; seleccionar el proyecto correcto, sin añadir paquetes
   ya presentes ni cambiar el identificador de Android.
4. Publicar [firestore.rules](firestore.rules) en el proyecto correcto.
5. Ejecutar el modo Firebase y crear cuentas de prueba propias.

Modelo: `users/{uid}/transactions/{txId}`, campos title, category, amount,
type (`income`/`expense`) y date (Timestamp). Las reglas exigen sesión y
propiedad del UID; no implementan validación exhaustiva del esquema.

El estudiante confirmó almacenamiento real; aislamiento y persistencia tras
reiniciar con Firebase real no se dan por comprobados únicamente por esa
confirmación. P4 verificó 16 casos de reglas en emuladores locales.

## Firma y compilación del AAB

```bash
flutter build appbundle --release
```

Salida: `build/app/outputs/bundle/release/app-release.aab`.
Ese comando conserva el modo demo por defecto y el clima HTTP; no activa
Firestore real dentro del artefacto.

- [android/key.properties.example](android/key.properties.example) contiene
  solo marcadores. En una instalación nueva sin clave previa, copiar a
  key.properties localmente y completar storePassword, keyPassword, keyAlias
  y storeFile. En este equipo ya existen: no sobrescribir ni regenerar la clave.
- storeFile se resuelve desde android/app. Nunca guardar la clave ni sus
  contraseñas en Git o en el informe.
- Si existe key.properties, se exigen las cuatro propiedades y se utiliza
  signingConfigs.release. Datos incompletos o una clave inválida fallan;
  no se ocultan mediante una firma debug.
- Si no existe, se usa debug como respaldo local con advertencia explícita.
- Google Services se aplica cuando existe el archivo Android local; el demo
  no exige conservar ese archivo dentro del repositorio.
- El manifiesto principal incluye INTERNET para todas las variantes.
- El AAB de P8 fue validado con bundletool 1.18.3 y su certificado debug
  fue confirmado. La validación estructural no es una prueba de instalación
  del AAB ni de aceptación en Google Play.
- En el seguimiento del 29/12/2026 se generó una clave propia fuera de Git,
  se guardaron contraseñas aleatorias solo en propiedades locales ignoradas
  y se restringieron permisos NTFS al usuario, SYSTEM y administradores.
  Se recompiló el AAB y se comprobaron firma, coincidencia de certificado,
  integridad ZIP y bundletool. Es una nueva evidencia, no una modificación
  retroactiva del AAB debug registrado en P8.

El archivo raíz de exclusiones protege propiedades, keystores, configuración
Android, cuentas de servicio con nombres habituales y archivos de entorno.
Las opciones Dart de Firebase contienen identificadores públicos; la
autorización depende de Auth y de las reglas. Las restricciones de API en
consola todavía requieren revisión.

## Límites y cierre

- No se publicó en Google Play, no se creó una pista ni un enlace de instalación.
- Hay clave propia local configurada. No se verificaron requisitos de cuenta,
  ficha ni aceptación en Play; la firma propia no equivale a publicación.
  El estudiante debe conservar copia privada del almacén y sus contraseñas.
- P7 detectó frames lentos en el emulador con trazado; no se afirma rendimiento
  de producción, ausencia de fugas o resultados con colecciones grandes.
- Las pruebas no cubren por completo el adaptador Firebase Auth y su bootstrap.
- P9 ejecutado en modo de solo lectura; rama y etiqueta publicadas. Informe,
  declaración y defensa pendientes. El estudiante autorizó el commit/push de
  los cambios documentales de firma; la etiqueta publicada no se mueve.
- No se inventan decisiones, iteraciones propias ni reflexiones del estudiante.

El registro de prompts está en [bitacora_prompts.md](docs/bitacora_prompts.md).
Conservar prompts completos y respuestas clave en el Anexo A del informe,
declarar la asistencia de IA y revisar cada cambio antes de aceptarlo.
