# Bitácora de prompts — Wallet UNSAAC RC 2

> **Plantilla.** Registra aquí cada ejecución relevante. El informe incluye una
> versión resumida; conserva esta bitácora en el repositorio para trazabilidad.
> No pegues secretos ni datos personales.

| ID | Fecha | Herramienta / modelo | Hito | Prompt (resumen) | Respuesta de la IA (síntesis) | Decisión (aceptado / corregido / rechazado) | Verificación |
|---|---|---|---|---|---|---|---|
| P0 | | | Exploración | | | | |
| P1 | | | Plan | | | | |
| P2 | | | H1 | | | | |
| P3 | | | H2 | | | | |
| P4 | | | H3 | | | | |
| P5 | | | H4 | | | | |
| P6 | | | H4 | | | | |
| P7 | 29/12/2026 | Codex / GPT-6 | H5a | Auditar suite, cobertura, rendimiento y seguridad sin nuevas funcionalidades. | 5 pruebas propias nuevas; dos escenarios reutilizados en integración Android; corrección de lecturas duplicadas, recuperación tras fallo de escritura y escaneo; documentos existentes completados. | Revisión del estudiante pendiente. Correcciones de la IA dentro de P7, sin atribuirle un P7-R1 al estudiante. | analyze limpio; suite 99/99; cobertura 1201/1437 = 83,58 %; integración Android 2/2; profile/DevTools; script: 6 fallos de P8 y 3 avisos. |
| P8 | | | H5 | | | | |
| P9 | | | Cierre | | | | |
| R1 | | | Corrección | | | | |
| R2 | | | Corrección | | | | |

## Notas de iteración

- **Fallo detectado en P7:** un inicio repetido de lectura generaba estados y consultas adicionales mientras la escucha anterior seguía viva. La primera guarda introdujo una regresión al reintentar tras un error de escritura; se corrigió recuperando el último resumen confirmado por la escucha sana. El escaneo también confundía identificadores públicos de Firebase con secretos.
- **Cómo se diagnosticó:** prueba de regresión con stream controlado, salida del script y contraste con documentación oficial de Firebase.
- **Prompt de reparación usado:** no hubo un prompt independiente del estudiante; fueron correcciones de la IA dentro de P7.
- **Pruebas de regresión agregadas:** `un inicio repetido no duplica una lectura que sigue activa` y `reintentar tras un fallo de escritura recupera la lectura aún activa`, en `test/base/movements_bloc_test.dart`; fallaron antes y pasaron después de sus correcciones.
- **Aprendizaje personal:** pendiente de la reflexión del estudiante; no se inventa.
