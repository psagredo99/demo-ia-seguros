---
tipo: tarea
ticket: DR-0020
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/29
actualizado: 2026-12-09
---
# DR-0020 · Prima anual en vista de vencimientos

## Contexto
Incidencia: la vista de lista de pólizas "En vigor que vencen en 90 días" (`Poliza__c/listViews/Vencen_en_90_dias`) no muestra la prima anual. La causa es que el metadato de la vista no incluye `PrimaAnual__c` en sus columnas; la vista "Todas" sí la muestra. Cambio solo de metadata. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Falta permiso de lectura sobre el campo?* → No: quien reporta lo lee vía Seguros_Tramitador (triage, `fuentes.md`).
- *¿Dónde va la columna?* → La petición no lo dice; tras `FechaVencimiento__c` y antes de `Mediador__c` (propuesta del triage, opción conservadora en CI).
- *¿Se tocan filtros u otras vistas?* → No: no se pide.

## Spec · criterios de aceptación
- [x] `Vencen_en_90_dias.listView-meta.xml` incluye `<columns>PrimaAnual__c</columns>` justo después de `FechaVencimiento__c` y antes de `Mediador__c`.
- [x] El resto de columnas, su orden, los filtros (Estado = En_vigor, vencimiento entre hoy y NEXT_N_DAYS:90), `filterScope` y la etiqueta no cambian.
- [x] Un usuario con Seguros_Tramitador ve la columna Prima anual con su importe en euros en la vista.
- [x] Sin cambios en Apex, LWC, permisos ni otras vistas.

## Decisiones
- **2026-12-09** · Columna `PrimaAnual__c` tras `FechaVencimiento__c` y antes de `Mediador__c`: la petición no indicaba posición.
- **2026-12-09** · No se tocan permisos: `PrimaAnual__c` ya tiene FLS en `Seguros_Tramitador` y `Seguros_Consulta`.
- **2026-12-09** · Cambio solo de metadata: developer y unit-testing se saltan (`skip`); sin Apex ni tests nuevos.

## Resultado
Rama `feature/DR-0020-prima-anual-vista-90-dias`. Issue [#29](https://github.com/psagredo99/demo-ia-seguros/issues/29), ticket DR-0020.
- Componente: `Poliza__c/listViews/Vencen_en_90_dias.listView-meta.xml` con una columna nueva (`PrimaAnual__c`). Filtros, `filterScope` y etiqueta intactos.
- Tests: ninguno (metadata-only).
- Review: APROBADO CON AVISOS; el aviso era esta nota (decisiones vacías), ya corregido.
