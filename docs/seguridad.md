# Revisión de seguridad — Wallet UNSAAC RC 2

> Revisión P7: 29/12/2026. No es una certificación MASVS ni un pentest.
> Los controles de release de P8 permanecen pendientes. No se publicaron
> recursos ni se utilizaron credenciales reales en las pruebas automatizadas.

## 1. Alcance y modelo de amenazas

- Activos: datos financieros del usuario, credenciales de acceso, configuración
  de Firebase y almacén de claves de firma.
- Actores: usuario autenticado, usuario anónimo, cliente con la app modificada.
- Fuera de alcance: seguridad del dispositivo físico, ingeniería inversa
  avanzada y ataques a la infraestructura de Google.

## 2. Autenticación y sesión

| Control | Evidencia | Resultado |
|---|---|---|
| Registro/inicio con correo y contraseña | `test/base/demo_auth_repository_test.dart`, `test/base/app_flows_test.dart` | Registro del repositorio y acceso demo probados; no equivalen a integración automatizada con Firebase real. |
| Restauración de sesión al reiniciar | `test/acceptance/hito2_auth_router_test.dart` | Restauración con repositorio vigente probada; reinicio del proceso con Firebase real pendiente de confirmación. |
| Cierre de sesión limpia el estado | `test/base/app_flows_test.dart` y `integration_test/wallet_flow_test.dart` | Cierre desde Perfil y expulsión de rutas privadas probados en widget y Android. |
| Rutas privadas bloqueadas sin sesión | H2 y recorrido completo de UI | Acceso a billetera y panel rechazado antes y después del cierre. |
| Errores sin filtrar detalles internos | H2 y pruebas de clima | Mensajes de dominio; no se muestran cuerpos HTTP ni mensajes crudos de Firebase. |

## 3. Reglas de Cloud Firestore

Reglas en [firestore.rules](../firestore.rules), incorporadas en `65d11cd`.

```text
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{uid}/transactions/{txId} {
      allow read, write: if request.auth != null && request.auth.uid == uid;
    }
  }
}
```

Pruebas de aislamiento realizadas:

| Caso | Usuario A | Usuario B | Resultado esperado | Evidencia |
|---|---|---|---|---|
| Leer colección propia | Propia | Propia | Permitido | P4: emuladores Auth/Firestore locales, HTTP 200. |
| Leer colección ajena | Ajena | Ajena | Denegado | P4: HTTP 403 en ambos sentidos. |
| Crear documento en ruta ajena | Ajena | Ajena | Denegado | P4: HTTP 403 en ambos sentidos. |
| Cliente sin sesión | — | — | Denegado | P4: lectura/escritura HTTP 403. |

P4 realizó 16 comprobaciones locales con identidades ficticias. En P7 se
revalidó la aceptación H3 dentro de la suite, sin modificar las reglas.
Las pruebas estáticas y FakeFirebaseFirestore no sustituyen al motor real de
reglas. La confirmación del estudiante de que aparecen movimientos en Firebase
no demuestra por sí sola aislamiento entre cuentas en producción.
Las reglas controlan propiedad, no validan el esquema completo de documentos.

## 4. Secretos y configuración

| Archivo | ¿Versionado? | Justificación |
|---|---|---|
| `lib/firebase_options.dart` | Sí; configuración local modificada por FlutterFire | Identificadores públicos, no credenciales de servidor. Restricciones de API en consola no verificadas. |
| `android/app/google-services.json` | No | Existe localmente; excluido en `.git/info/exclude`. Exclusión portable pendiente de P8. |
| `android/key.properties` | No | Ausente; ignorado por `android/.gitignore`. Configuración release pendiente. |
| `*.jks` / `*.keystore` | No | Sin coincidencias versionadas; Android tiene exclusiones locales al subárbol. Falta protección en el archivo raíz para P8. |
| `android/key.properties.example` | No | Todavía no existe; se creará en P8. |

Comandos de verificación ejecutados:

```bash
git ls-files -- android/app/google-services.json android/key.properties
git check-ignore -v android/app/google-services.json android/key.properties
git log --all --format= --name-only -- '**/google-services.json' '**/key.properties' '*.jks' '*.keystore' '*serviceAccount*'
bash tool/verificar_entrega.sh --coverage
```

## 5. OWASP MASVS (revisión académica)

Referencia: [OWASP MASVS](https://mas.owasp.org/MASVS/). Se emplean los nombres
oficiales de los grupos para evitar atribuir a un control una verificación no
realizada. La resiliencia funcional de red no equivale a MASVS-RESILIENCE,
que trata resistencia a ingeniería inversa y manipulación.

| Control MASVS | Aplica | Evidencia / decisión |
|---|---|---|
| MASVS-AUTH: autenticación y autorización | Sí | Firebase Auth como proveedor; guardián y reglas por UID probados. No se auditó internamente el SDK. |
| MASVS-STORAGE: almacenamiento | Sí | No se detectaron archivos sensibles versionados ni patrones evidentes de claves privadas en el código revisado; no se inspeccionó el almacenamiento nativo del SDK. |
| MASVS-NETWORK: comunicaciones | Sí | Endpoint de clima HTTPS; sin URLs HTTP externas en `lib/`. No se realizó auditoría TLS ni verificación de restricciones de claves en consola. |
| MASVS-PLATFORM: plataforma | Sí | INTERNET está en debug/profile, no en el manifiesto principal: pendiente P8. |
| MASVS-CODE: calidad | Sí | Dependencias de aplicación conservadas y fijadas; análisis y pruebas ejecutados. No se realizó un análisis completo de vulnerabilidades de terceros. |
| MASVS-PRIVACY: privacidad | Sí | Pruebas con datos ficticios; sin print/debugPrint en `lib/`; no se exportaron datos reales del usuario. |
| MASVS-RESILIENCE: ingeniería inversa/manipulación | Fuera de alcance | No se evaluaron medidas antimanipulación ni se afirma conformidad. |

## 6. Hallazgos

| N.º | Hallazgo | Riesgo (alto/medio/bajo) | Acción tomada | Estado |
|---|---|---|---|---|
| 1 | El escaneo trataba cualquier identificador de API de Firebase como secreto y recorría archivos ignorados. | Medio: falso positivo y resultado engañoso | Escanear archivos versionados y candidatos no ignorados; clasificar identificadores Firebase solo en sus archivos conocidos, sin omitir detección de claves privadas. | Corregido en P7. |
| 2 | El control de firma aceptaba la mera aparición de `signingConfigs`, incluso al usar debug. | Medio | Exigir referencia explícita a una configuración release. | Control fortalecido; configuración pendiente P8. |
| 3 | Permiso principal, firma condicional, plantilla y exclusiones raíz incompletos. | Alto para entregar una variante de producción | No anticipar P8; conservar fallos visibles en el script. | Abierto, P8. |
| 4 | Sin secretos privados evidentes ni archivos de firma versionados en las búsquedas realizadas. | Riesgo residual no cuantificado | Revisar archivos actuales y nombres sensibles en el historial; no interpretar esta búsqueda como garantía absoluta. | Revisión realizada; controles de consola pendientes. |

## 7. Conclusión

- Nivel de riesgo residual: no listo para release hasta cerrar P8.
- Limitaciones: configuración real de Firebase aportada por el estudiante; no
  se verificaron restricciones de API, aislamiento en producción ni almacenamiento
  nativo de credenciales. La documentación de Firebase aclara que sus claves de
  cliente son públicas por diseño: https://firebase.google.com/docs/projects/api-keys.
- Revisión técnica: Codex; aceptación y revisión final del estudiante pendientes.

Último script P7: suite 99/99, cobertura 1201/1437 (83,58 %), código de salida 1.
Permanecen seis fallos explícitos de P8: INTERNET en manifiesto principal,
plantilla de firma, lectura de propiedades, configuración de firma release y
dos controles de exclusiones en el archivo raíz. Tres avisos: lcov ausente,
restricciones de API Firebase no verificadas y AAB ausente. No se usó skip ni
se rebajaron los requisitos para presentar la entrega como lista.
