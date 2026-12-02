---
tipo: tarea
ticket: DR-0011
estado: en curso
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
- [ ] La columna 'Tipo' de `COLUMNAS_SINIESTROS` usa `fieldName: 'Tipo__c'`.
- [ ] En la ficha de un asegurado con siniestros abiertos la columna Tipo muestra el tipo (etiqueta del picklist) de cada fila.
- [ ] La etiqueta de la columna sigue siendo 'Tipo'; el resto de columnas y la tabla de pólizas no cambian.
- [ ] Sin cambios en Apex, metadatos ni permisos.

## Decisiones
- Corrección mínima de una línea: solo el `fieldName`.

## Resultado
_Pendiente._
