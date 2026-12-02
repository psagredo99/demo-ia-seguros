---
tipo: tarea
ticket: DR-0006
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/9
actualizado: 2026-12-02
---
# DR-0006 · Umbral de prioridad Media

## Contexto
El siniestro SIN-000020 (importe reclamado 1.840 €) tiene prioridad Baja y quien lo reporta espera Media. La prioridad la calcula `SiniestroTriggerHandler` con `UmbralPrioridadConfig` a partir de `UmbralPrioridad__mdt` (Alta ≥ 10.000 €, Media ≥ 2.000 € antes del cambio, resto Baja), así que con el umbral actual 1.840 € da Baja. Código, datos y permisos son correctos: lo que se pide es otro umbral. Es un relanzamiento: la respuesta propuesta como consulta se rechazó y el caso pasa a defecto confirmado.

Notas relacionadas: [[Modelo de datos]], [[SIN-04 Alta de siniestro]], [[Pólizas]].

## Dudas resueltas
- *¿Qué umbral Media nuevo?* → 1.800 € (opción por defecto del triage; el issue solo da 1.840 € como ejemplo).
- *¿Se recalculan los siniestros existentes?* → No desde el pipeline. El trigger solo recalcula al crear o al cambiar el importe y un batch de recálculo no se ha pedido. SIN-000020 y los demás siniestros existentes entre 1.800 y 1.999,99 € se corrigen con una actualización puntual de datos tras el despliegue, hecha por una persona.
- *¿Hay que tocar código?* → No. `UmbralPrioridadConfig` ya lee la Custom Metadata y los tests no dependen de 2.000 € (usan 15.000 €).

## Spec · criterios de aceptación
- [x] `UmbralPrioridad.Media` tiene `ImporteMinimo__c` = 1800; Alta sigue en 10.000.
- [ ] Un siniestro nuevo de 1.840 € se crea con prioridad Media. *(Pendiente de verificar en DEV tras el deploy.)*
- [ ] 1.800 € da Media y 1.799,99 € da Baja (límite con ≥). *(Pendiente de verificar en DEV tras el deploy; sin test automático de límites.)*
- [x] ≥ 10.000 € sigue dando Alta (Alta no se toca; a nivel de cambio).
- [x] Sin cambios en Apex ni en el trigger; `SiniestroTriggerHandlerTest` no depende de 2.000 € (usa 15.000 €). *(Ejecución en DEV pendiente tras el deploy.)*
- [x] La memoria recoge el nuevo umbral ([[Modelo de datos]]) y la decisión fechada en [[Pólizas]].

## Decisiones
- **2026-12-02** · Umbral Media en 1.800 € (opción por defecto, sin confirmación en CI).
- **2026-12-02** · Sin recálculo automático de los siniestros existentes: corrección puntual de datos tras el despliegue (SIN-000020 incluido).

## Resultado
Cambio de configuración, sin Apex.

- **Componente:** Custom Metadata `UmbralPrioridad.Media` (`customMetadata/UmbralPrioridad.Media.md-meta.xml`): `ImporteMinimo__c` de 2000 a 1800. Alta (10.000) intacta. `UmbralPrioridadConfig` lo lee sin cambios.
- **Pipeline:** design y admin hechos; developer y unit-testing saltados (`skip` en `pipeline-plan`); sin tests nuevos.
- **Review:** APROBADO CON AVISOS. Avisos: memoria pendiente (resuelto aquí). Sugerencia abierta: añadir tests de límite (1.800 / 1.799,99 / 1.840) y un lote de 251+ en `SiniestroTriggerHandlerTest`.
- **Pendiente tras el deploy (persona):** el trigger solo recalcula al crear o cambiar el importe. SIN-000020 y los siniestros existentes entre 1.800 y 1.999,99 € siguen en Baja hasta una actualización puntual de datos. Verificar en DEV los criterios sin marcar.
- **Origen:** issue #9, ticket DR-0006. Rama `feature/DR-0006-umbral-prioridad-media`.
