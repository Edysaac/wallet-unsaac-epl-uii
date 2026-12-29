# Checklist de publicación — Wallet UNSAAC RC 2

> Evidencia P8, 29/12/2026. No se publicó en Google Play.
> Firma condicional preparada; el AAB generado usa **debug de respaldo**.
> No existe key.properties local. No se presenta como firma de producción.

## 1. Versión y configuración

- [x] pubspec declara `2.0.0+2`; manifiesto release fusionado confirma
      versionName 2.0.0 y versionCode 2.
- [ ] Comparación con el versionCode de una entrega previa en Play:
      no comprobada; no se modificó la versión para inventar ese incremento.
- [x] applicationId y paquete: `pe.edu.unsaac.wallet_unsaac`, sin cambios.
- [x] compileSdk 36, targetSdk 36 y minSdk 24; obtenidos de FlutterExtension
      instalado y del manifiesto release fusionado.
- [x] INTERNET declarado en el manifiesto principal y presente en el fusionado.
- [x] Demo revisado en Android (P5/P6), integración demo Android 2/2 (P7)
      y AAB release compilado (P8). No se instaló el AAB directamente.

## 2. Firma y AAB

- [x] [key.properties.example](../android/key.properties.example) contiene
      storePassword, keyPassword, keyAlias y storeFile sin valores reales.
      Incluido en el checkpoint P8; consultar su hash en el historial Git.
- [ ] Clave propia de release configurada localmente: pendiente. No se creó
      un keystore ni un archivo real de contraseñas.
- [x] Gradle configura signingConfigs.release y lo selecciona si existe
      android/key.properties; exige las cuatro propiedades no vacías.
- [x] Sin propiedades locales, el build usa debug con advertencia explícita.
      No se considera una firma definitiva.
- [x] Las exclusiones raíz cubren propiedades, keystores, configuración
      Android y archivos de entorno; comprobadas mediante git check-ignore.
- [x] `flutter build appbundle --release` terminó con código 0 y generó
      `build/app/outputs/bundle/release/app-release.aab`.
- [x] bundletool 1.18.3 validate terminó con código 0. La herramienta auxiliar
      se descargó temporalmente desde su repositorio oficial y se eliminó;
      no se añadió una dependencia al proyecto.
- [x] ZIP íntegro; BundleConfig.pb y manifiesto del módulo base presentes.
      Certificado del bloque de firma identificado como Android Debug.

Artefacto real:

| Dato | Resultado |
|---|---|
| Tamaño | 56 625 504 bytes = 54,00 MiB |
| SHA-256 | `7c51a732acc950c18218773c7108d4d79d7b2b8c53b80d294f5e1d6e57b20ba6` |
| Modo de aplicación | Demo por defecto, clima HTTP; el comando no activa USE_FIREBASE. |
| Firma utilizada | Android Debug; no había key.properties. |
| Firma de producción | Pendiente; la rama con clave real no se probó con un keystore propio. |
| Instalación del AAB | No realizada; validación estructural no equivale a instalación ni aceptación en Play. |

jarsigner (JDK 25) informó `jar verified` con avisos de certificado autofirmado,
cadena no confiable, ausencia de timestamp y diferencias de lectura
JarFile/JarInputStream del contenedor. No se reempaquetó el AAB para ocultarlos.
bundletool aceptó su estructura. El certificado se comprobó leyendo el bloque
público de firma con keytool; la lectura inicial localizada de keytool falló y
se repitió correctamente con idioma inglés. Ninguna de estas verificaciones
convierte el certificado debug en una clave de producción.

## 3. Firebase y seguridad

- [x] Reglas estrictas por UID, sin permiso global; P4 comprobó 16 casos en
      emuladores y la aceptación posterior permanece en verde.
- [ ] Aislamiento entre dos cuentas en Firebase de producción: pendiente de
      confirmación; ver datos en la consola no demuestra ese aislamiento.
- [x] Sin archivos de firma ni google-services.json versionados en las búsquedas.
      La configuración Android existe solo localmente y ahora tiene exclusión
      portable en el archivo raíz.
- [x] Identificadores públicos Firebase diferenciados de secretos privados.
- [ ] Restricciones de API en consola: no verificadas.
- [x] Cierre de sesión y guardián probados en widget e integración Android demo.
- [x] Análisis sin observaciones y script sin fallos de configuración.
- [x] Google Services condicionado a la presencia del archivo Android local;
      la configuración del demo no obliga a versionarlo.

## 4. Contenido de tienda (si aplica)

No aplica a la ejecución realizada: no se creó una ficha, pista ni enlace.

Pasos documentados para una futura pista interna, no ejecutados:
1. Preparar una clave de subida propia fuera de Git y regenerar/verificar el AAB.
2. Con autorización expresa y cuenta de Play Console, completar ficha, público,
   políticas de privacidad y seguridad de datos según los datos realmente tratados.
3. Crear una versión en la pista de pruebas internas, seleccionar testers
   y revisar los avisos antes de habilitar la distribución.
4. Conservar la evidencia real y el enlace de participación solo si se genera.

La pista interna y Internal App Sharing son mecanismos distintos:
- https://support.google.com/googleplay/android-developer/answer/9845334
- https://support.google.com/googleplay/android-developer/answer/9844679

No se propone publicar la app como parte de esta evaluación.
Datos tratados: correo/UID para sesión; título, categoría, monto, tipo y fecha
de movimientos por usuario; clima de coordenadas fijas de Cusco. No se enviaron
datos financieros a Open-Meteo. No se declara una política de privacidad
publicada ni una ficha de seguridad de datos que no se haya completado.

## 5. Evidencias para el informe

| Evidencia | Archivo o registro | Estado |
|---|---|---|
| Análisis y pruebas | Script P8 con cobertura | Suite 99/99 y análisis limpio. |
| Cobertura | coverage/lcov.info; detalle en rendimiento.md | Último valor P8 en la bitácora; no se excluyeron archivos. |
| Reglas | firestore.rules, aceptación y registro de emuladores P4 | Verificadas localmente; límites de producción declarados. |
| AAB | Ruta, tamaño y SHA-256 anteriores | Generado y validado; firma debug explícita. |
| Instalación en dispositivo | Integración Android demo P7 | 2/2; no es instalación del AAB de P8. |
| Seguridad | seguridad.md | Configuración cerrada; restricciones de consola pendientes. |
| Rendimiento | rendimiento.md; capturas DevTools P7 en el chat | Profile medido; sin atribuir mejora temporal no medida a P8. |

## 6. Cierre

- [x] README actualizado y documentación existente de seguridad/rendimiento coherente.
- [x] Revisión de archivos seleccionables para Git; secretos y artefactos excluidos.
- [x] Autorización del estudiante para guardar los cambios de P8 en Git.
- [x] Checkpoint de P8 y configuración Firebase; consultar el hash en el historial.
- [ ] Revisión adversarial P9, etiqueta v2.0.0-rc2 y publicación remota: pendientes.
- [ ] Informe PDF y declaración firmada: pendientes del estudiante.
- [ ] Defensa ensayada: pendiente del estudiante.

Referencia de compilación/firma: https://docs.flutter.dev/deployment/android.
