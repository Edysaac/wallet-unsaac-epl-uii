# Bitácora de prompts — Wallet UNSAAC RC 2

> Registro de ejecuciones reales. P0–P6 se completaron retrospectivamente en P8
> a partir del historial de esta conversación y de los checkpoints Git; las
> fechas son las de ejecución, no la fecha de transcripción. No se reconstruyen
> decisiones personales no expresadas. Los prompts completos van en el Anexo A
> del informe; aquí se conservan sus resúmenes. Sin secretos ni datos personales.

| ID | Fecha | Herramienta / modelo | Hito | Prompt (resumen) | Respuesta de la IA (síntesis) | Decisión (aceptado / corregido / rechazado) | Verificación |
|---|---|---|---|---|---|---|---|
| P0 | 28/12/2026 | Codex / GPT-6 | Exploración | Leer capas, flujos, TODO y aceptación sin cambios. | Mapa, riesgos y diferencias entre documentación y código. | Entregado; sin decisión individual textual registrada. | Lectura y estado Git; 30 casos base y 46 de aceptación contados, no ejecutados en P0. |
| P1 | 28/12/2026 | Codex / GPT-6 | Plan | Planificar cinco hitos, pruebas, riesgos y checkpoints. | Plan secuencial con ocho pruebas propias propuestas; pendientes release reservados para P8. | Aceptado expresamente por el estudiante. | Contraste con guía, P0 y aceptación; sin modificaciones. |
| P2 | 28/12/2026 | Codex / GPT-6 | H1 | Actualización y errores del BLoC de movimientos. | Flujo reactivo y tres pruebas propias; autocorrección del doble por zona de errores. | Cambios aceptados; checkpoint 04f2458. | H1 6/6; base 33/33; analyze limpio. |
| P3 | 28/12/2026 | Codex / GPT-6 | H2 | Restaurar sesión, traducir errores y proteger rutas. | Tres componentes completados, dos pruebas añadidas y comprobación interactiva en Android. | Checkpoint 1f0c6f5; sin rechazo/corrección personal textual registrada. | H2 12/12; base 35/35; analyze limpio; rutas y cierre demo comprobados. |
| P4 | 28/12/2026 | Codex / GPT-6 | H3 | CRUD Firestore, mapper y reglas por UID. | Repositorio y reglas implementados; tres pruebas; mapper conservado. | Checkpoint 65d11cd; sin rechazo/corrección personal textual registrada. | Repositorio 8/8; reglas 2/2; base 38/38; analyze limpio; 16/16 comprobaciones locales en emuladores. |
| P5 | 28/12/2026 | Codex / GPT-6 | H4a | Errores REST y reintento del clima. | Clasificación de fallos, seis pruebas y revisión Android con/sin red. | Commit autorizado por el estudiante: 3bb55ad. | Clima 7/7; base 44/44; regresión H1–H3 28/28; analyze limpio; reintento real comprobado fuera de tests. |
| P6 | 28/12/2026 | Codex / GPT-6 | H4b | Cálculo, filtros y gráficas sin cambiar contratos. | Calculadora y gráficas completadas; cuatro pruebas; capturas demo y vacío. | Commit autorizado por el estudiante: 2dae26a. | Panel 11/11; base 48/48; aceptación 46/46; analyze limpio; revisión visual Android. |
| P7 | 29/12/2026 | Codex / GPT-6 | H5a | Auditar suite, cobertura, rendimiento y seguridad sin nuevas funcionalidades. | 5 pruebas propias nuevas; dos escenarios reutilizados en integración Android; corrección de lecturas duplicadas, recuperación tras fallo de escritura y escaneo; documentos existentes completados. | Aceptado expresamente por el estudiante; checkpoint 8fd49d7. Autocorrecciones dentro de P7, sin atribuirle un P7-R1 al estudiante. | analyze limpio; suite 99/99; cobertura 1201/1437 = 83,58 %; integración Android 2/2; profile/DevTools; script P7: 6 fallos de P8 y 3 avisos. |
| P8 | 29/12/2026 | Codex / GPT-6 | H5b | Configurar manifiesto, firma condicional, exclusiones y documentación; generar AAB sin publicar. | INTERNET principal, plantilla, firma condicional y documentación; AAB de 54,00 MiB validado con bundletool, certificado debug confirmado. | Autorizado por el estudiante para guardar en Git. No se generó clave privada ni se publicó. Hash del checkpoint disponible en el historial. | build release aprobado; script con cobertura: 99/99 y 83,58 %, 0 fallos y 3 avisos; ZIP y manifiesto verificados. |
| P9 | Pendiente | — | Cierre | No ejecutado. | — | Requiere prompt oficial del estudiante. | Pendiente. |
| R1 | Pendiente | — | Corrección propia | No se recibió un prompt independiente de reparación. | — | No se cuenta como ejecución. | Pendiente si surge un problema real. |
| R2 | Pendiente | — | Corrección propia | No se recibió un segundo prompt independiente de reparación. | — | No se cuenta como ejecución. | Pendiente si surge un problema real. |

## Notas de iteración

- **Fallo detectado en P7:** un inicio repetido de lectura generaba estados y consultas adicionales mientras la escucha anterior seguía viva. La primera guarda introdujo una regresión al reintentar tras un error de escritura; se corrigió recuperando el último resumen confirmado por la escucha sana. El escaneo también confundía identificadores públicos de Firebase con secretos.
- **Cómo se diagnosticó:** prueba de regresión con stream controlado, salida del script y contraste con documentación oficial de Firebase.
- **Prompt de reparación usado:** no hubo un prompt independiente del estudiante; fueron correcciones de la IA dentro de P7.
- **Pruebas de regresión agregadas:** `un inicio repetido no duplica una lectura que sigue activa` y `reintentar tras un fallo de escritura recupera la lectura aún activa`, en `test/base/movements_bloc_test.dart`; fallaron antes y pasaron después de sus correcciones.
- **Aprendizaje personal:** pendiente de la reflexión del estudiante; no se inventa.
