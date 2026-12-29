# Informe breve de rendimiento — Wallet UNSAAC RC 2

> Revisión P7, 29/12/2026. Mediciones reales, no estimaciones. Se usó el modo
> demo sin red para evitar datos personales y variabilidad de servicios externos.
> La captura profile corresponde al estado anterior a la corrección de lecturas
> repetidas; no se atribuye a esa corrección una mejora temporal no medida.

## 1. Entorno de medición

| Elemento | Valor |
|---|---|
| Dispositivo / emulador | sdk gphone64 x86 64, emulator-5554; no dispositivo físico |
| Versión de Android | Android 17, API 37 |
| Flutter / Dart | 3.47.5 / 3.13.4; DevTools 2.60.0 |
| Modo (debug / profile / release) | Profile, backend Impeller/OpenGLES |
| Fecha de medición | 29/12/2026 |
| Datos y condiciones | 10 movimientos demo; clima local; trazado de construcciones de widgets activado durante la muestra; automatización ADB/UIAutomator |

## 2. Escenarios observados

| Escenario | Acción del usuario | Métrica observada | Captura |
|---|---|---|---|
| Arranque e inicio de sesión | Iniciar app profile y acceder con el botón demo | No se midió arranque en frío; el recorrido registrado comienza después de arrancar. | No afirmar tiempo de arranque. |
| Carga de la billetera | Acceso demo | Incluida en la muestra conjunta; sin cronometraje aislado. | Captura DevTools Performance compartida en chat P7. |
| Alta/edición de movimiento | Recorrido CRUD completo | Prueba de integración Android aprobada; no es una medición de latencia. | `integration_test/wallet_flow_test.dart` |
| Navegación al panel | Billetera → Panel → Perfil → Panel | Muestra de 164 eventos Flutter.Frame; detalles abajo. | Captura DevTools Performance. |
| Gráficas con 10–30 movimientos | 10 movimientos; filtros Egresos, Ingresos y Todos | Trazas: DashboardPage, _DashboardContent, CategoryChart y MonthlyChart se construyeron 4 veces cada uno. | Timeline de VM Service, misma sesión de DevTools. |
| Error de clima + reintento | Botón de reintento con repositorio controlado | Prueba widget: fallo → botón → carga → éxito; no se midieron red ni KB en profile. | `test/base/weather_card_test.dart` |

Muestra conjunta de 164 frames recibidos por VM Service durante el recorrido:

| Etapa | Mediana | Percentil 95 | Máximo | Frames > 16,667 ms |
|---|---:|---:|---:|---:|
| UI (`build`) | 3,285 ms | 33,804 ms | 159,505 ms | 19/164 |
| Raster | 22,044 ms | 34,462 ms | 107,226 ms | 127/164 |

DevTools mostró un promedio de 39 FPS para su ventana de registro; esa ventana
no equivale exactamente a la muestra de 164 eventos del cliente de VM Service.
No se confunden sus conteos. El frame 239 seleccionado en DevTools mostró fases
Build de 0,2 ms, Paint de 0,2 ms y Raster de 11,1 ms: un frame favorable no
representa toda la muestra. La vista Memory mostró aproximadamente 15,3 MB
de heap Dart tras navegar. No es RSS total ni prueba de ausencia de fugas.

Las capturas Performance y Memory fueron entregadas como evidencias en el chat
P7; deben conservarse en el informe. No contienen datos de una cuenta real.

## 3. Hallazgos y correcciones

| N.º | Hallazgo | Evidencia | Cambio aplicado | Antes / después |
|---|---|---|---|---|
| 1 | Se podían iniciar lecturas paralelas de movimientos al repetir el evento de inicio. | La prueba nueva falló con Loading/Ready duplicados. | Guarda de escucha activa con liberación en finally; conserva emit.forEach y los contratos. Un reintento tras fallo de escritura recupera el último resumen confirmado por el stream todavía sano, sin crear otra escucha. | Antes: 4 estados en vez de 2. La primera guarda dejaba el error de escritura sin recuperación; una segunda regresión lo detectó y se corrigió. No se midió una mejora de FPS por estos cambios. |
| 2 | Frames lentos, principalmente en raster. | Tabla de 164 frames y captura DevTools. | Sin cambio de renderizado: emulador y trazado influyen; falta comparación en dispositivo físico sin instrumentación adicional. | Medición observada, no una optimización demostrada. |
| 3 | La lista construye widgets de todos los movimientos; el panel calcula al reconstruirse. | Lectura de WalletHomePage/DashboardPage y trazas con 10 elementos. | No se agregó memoización ni una lista virtualizada sin evidencia de volumen alto. | 4 construcciones del panel durante 4 selecciones observadas; escenario de 50–100 movimientos pendiente. |

Revisión estática realizada:

- La tarjeta del clima tiene su propio BlocBuilder; no recalcula totales del panel.
- Hay widgets const y separación entre presentación y cálculo puro.
- La lista actual es adecuada únicamente para el volumen observado; no se
  concluye rendimiento aceptable con colecciones grandes.
- El cálculo agrupa en una pasada y ordena categorías/meses; no se midió un
  benchmark de 1 000 movimientos.
- Las animaciones de fl_chart forman parte de la muestra profile, con jank observado.
- Se generó un APK profile de 34,2 MB, no un AAB ni una variante firmada de producción.

## 4. Pruebas de rendimiento

Comandos y resultados:

```bash
flutter analyze
flutter test
flutter test --coverage
flutter test integration_test/wallet_flow_test.dart -d emulator-5554 --dart-define=USE_LIVE_WEATHER=false
flutter run --profile -d emulator-5554 --dart-define=USE_LIVE_WEATHER=false
```

Línea base: 94 pruebas aprobadas, 975/1428 líneas (68,28 %).
Cierre de P7 del script con cobertura: 99 pruebas aprobadas,
1201/1437 líneas (83,58 %; el script muestra 83,6 %).
Integración Android: 2/2 recorridos demo, ejecutados también después de corregir
las lecturas duplicadas. Estas dos ejecuciones reutilizan escenarios widget:
no se contabilizan otra vez como casos propios diferentes.

| Capa | Líneas cubiertas / instrumentadas | Cobertura |
|---|---:|---:|
| Dominio | 115/133 | 86,47 % |
| Datos | 201/234 | 85,90 % |
| Presentación | 743/891 | 83,39 % |
| Core y composición (incluye opciones Firebase) | 142/179 | 79,33 % |
| Total | 1201/1437 | 83,58 % |

Brechas de la última ejecución: adaptador FirebaseAuthRepository 0/21,
FirebaseBootstrap 0/11, opciones generadas Firebase 0/4 y eventos de clima 0/4.
No se agregaron pruebas triviales de constructores para subir la cifra.
La cobertura incluye opciones generadas; no se excluyeron archivos para
alcanzar el umbral. No se midió cobertura de funciones con lcov porque la
herramienta no está instalada.

## 5. Conclusión

- Principal observación: raster lento en el emulador con trazado; no se aisló
  un cuello de botella de código que justifique una reescritura de widgets.
- Impacto comprobado: eliminación de lecturas duplicadas y aumento de cobertura
  mediante flujos reales de UI. No se afirma una mejora de tiempos no medida.
- Limitaciones: sin dispositivo físico, sin carga de 50–100 movimientos, sin
  medición de arranque en frío, sin prueba prolongada de memoria y sin red real
  en profile. Una instantánea de heap no descarta fugas.
- Referencias: https://docs.flutter.dev/perf/ui-performance y
  https://docs.flutter.dev/tools/devtools/performance. El modo debug no se usó
  para afirmar rendimiento de producción.

## Actualización de artefacto P8 (29/12/2026)

`flutter build appbundle --release` terminó correctamente y produjo un AAB de
56 625 504 bytes (54,00 MiB). Es un paquete multi-ABI, no comparable directamente
con el APK profile de 34,2 MB. Se conservó versión 2.0.0+2 y paquete original;
compile/target SDK 36, minSdk 24. El artefacto usa el modo demo y clima HTTP por
defecto y firma debug de respaldo, no una clave propia de producción.
ZIP comprobado, bundletool 1.18.3 validate aprobado. No se midieron tiempos de
arranque, FPS ni memoria de este AAB; permanecen las limitaciones de P7.

## Seguimiento local de firma (29/12/2026)

Con la misma fuente y una clave propia local fuera de Git, se recompiló el AAB:
56 625 582 bytes (54,00 MiB), certificado coincidente con el almacén y distinto
de Android Debug. jarsigner y bundletool validaron el nuevo artefacto. No se
atribuyen mejoras de rendimiento a un cambio de firma. La última ejecución
del script del seguimiento registró 99/99 y 1199/1437 líneas (83,44 %); los
valores de P7/P8 anteriores corresponden a sus respectivas ejecuciones.
