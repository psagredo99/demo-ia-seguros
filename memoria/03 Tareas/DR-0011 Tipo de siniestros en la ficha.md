---
tipo: tarea
ticket: DR-0011
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/16
actualizado: 2026-12-02
---
# DR-0011 · Tipo de siniestros en la ficha

## Contexto
Incidencia: en la ficha del asegurado, la tabla de siniestros abiertos del resumen (`resumenAsegurado`, vista 360) muestra vacía la columna Tipo. La causa es el `fieldName` de la columna en `resumenAsegurado.js`: `TipoSiniestro` (no existe) en vez de `Tipo__c`. Regresión del commit `ff65cfc` («renombra columna de tipo de siniestro»), que cambió el campo en lugar de la etiqueta. Mismo patrón que [[DR-0008 Importe de siniestros en la ficha]]. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Faltan datos o permisos?* → No: los siniestros tienen `Tipo__c` informado y los permisos son correctos (triage, `fuentes.md`).
- *¿Hay que tocar el selector?* → No: `SiniestroSelector` ya devuelve `toLabel(Tipo__c)`.
- *¿Se cambia la etiqueta de la columna?* → No: se mantiene 'Tipo'; no se pide otra (decisión conservadora en modo CI).

## Spec · criterios de aceptación
- [x] La columna 'Tipo' de `COLUMNAS_SINIESTROS` usa `fieldName: 'Tipo__c'`.
- [x] En la ficha de un asegurado con siniestros abiertos la columna Tipo muestra el tipo (etiqueta del picklist) de cada fila.
- [x] La etiqueta de la columna sigue siendo 'Tipo'; el resto de columnas y la tabla de pólizas no cambian.
- [x] Sin cambios en Apex, metadatos ni permisos.

## Decisiones
- Corrección mínima de una línea: solo el `fieldName`.
- Regla para columnas de `lightning-datatable`: renombrar es cambiar `label`, nunca `fieldName`. Segunda vez que pasa (antes [[DR-0008 Importe de siniestros en la ficha]]).
- Admin y unit-testing saltados (`pipeline-plan.md`): no hay Apex ni metadata.

## Resultado
- **Componente:** LWC `resumenAsegurado`, `COLUMNAS_SINIESTROS`: la columna 'Tipo' vuelve a `fieldName: 'Tipo__c'` (fix `f015d39`).
- **Tests:** sin cambios de Apex, no aplica.
- **Review:** APROBADO, 0 críticos, 0 avisos.
- **Origen:** issue #16, ticket DR-0011, PR #17.
