---
tipo: tarea
ticket: SIN-04
estado: hecho
frente: "[[Pólizas]]"
actualizado: 2026-11-25
---
# SIN-04 · Alta de siniestro

## Contexto
Los tramitadores rellenaban a mano el estado, la fecha de declaración y la prioridad, con criterios distintos.

## Dudas resueltas
- *¿Cómo se decide la prioridad?* → Por importe reclamado, con umbrales configurables (`UmbralPrioridad__mdt`).
- *¿Se puede reabrir un siniestro pagado?* → No: Rechazado, Pagado y Cerrado son finales (20/11).

## Spec · criterios de aceptación
- [x] Alta sin estado → Abierto.
- [x] Alta sin fecha de declaración → hoy.
- [x] Prioridad calculada desde el importe; se recalcula si cambia el importe.
- [x] Un siniestro en estado final no cambia de estado.
- [x] Probado con 251 registros.

## Resultado
`SiniestroTriggerHandler` + `UmbralPrioridadConfig` + `SiniestroTriggerHandlerTest`.
