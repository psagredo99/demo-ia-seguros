---
tipo: tarea
ticket: DR-0008
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/12
actualizado: 2026-12-02
---
# DR-0008 · Importe de siniestros en la ficha

## Contexto
Incidencia: en la ficha del asegurado, la tabla de siniestros abiertos del resumen (`resumenAsegurado`, vista 360) muestra vacía la columna Importe (€). Los siniestros tienen el importe reclamado informado y el usuario tiene permiso de lectura sobre el campo. La causa es el `fieldName` de la columna en `resumenAsegurado.js`: `ImporteReclamado_c` (falta un guion bajo) en vez de `ImporteReclamado__c`. Regresión del commit `29f7de5`. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Faltan datos o permisos?* → No: los registros tienen `ImporteReclamado__c` y los permission sets dan lectura (triage, `fuentes.md`).
- *¿Hay que tocar el selector?* → No: `SiniestroSelector` ya consulta `ImporteReclamado__c`.
- *¿Se cambia el tipo de la columna (p. ej. a moneda)?* → No: no se pide; se mantiene `type: 'number'` como estaba antes de la regresión.

## Spec · criterios de aceptación
- [x] La columna 'Importe (€)' de `COLUMNAS_SINIESTROS` usa `fieldName: 'ImporteReclamado__c'`.
- [x] En la ficha de un asegurado con siniestros abiertos la columna muestra el importe reclamado de cada fila.
- [x] El resto de columnas y la tabla de pólizas no cambian.
- [x] Sin cambios en Apex, metadatos ni permisos.

## Decisiones
- Corrección mínima de una sola línea: solo el `fieldName`; se mantiene `type: 'number'`.
- Sin Apex, metadatos ni permisos: el selector ya devolvía el campo.
- Admin y unit-testing saltados: el cambio es de un LWC sin tests jest.

## Resultado
Rama `feature/DR-0008-importe-siniestros-ficha`, PR #13 (borrador). Issue de origen: #12.

- **Componente:** LWC `resumenAsegurado` (`COLUMNAS_SINIESTROS`): `ImporteReclamado_c` → `ImporteReclamado__c`.
- **Tests:** ninguno nuevo (LWC sin jest, sin Apex).
- **Review:** APROBADO, 0 avisos.
- **Origen del fallo:** errata del commit `29f7de5` (refactor de columnas de siniestros).
- Frente: [[Pólizas]].
