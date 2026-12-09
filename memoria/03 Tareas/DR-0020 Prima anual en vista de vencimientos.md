---
tipo: tarea
ticket: DR-0020
estado: en curso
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
- [ ] `Vencen_en_90_dias.listView-meta.xml` incluye `<columns>PrimaAnual__c</columns>` justo después de `FechaVencimiento__c` y antes de `Mediador__c`.
- [ ] El resto de columnas, su orden, los filtros (Estado = En_vigor, vencimiento entre hoy y NEXT_N_DAYS:90), `filterScope` y la etiqueta no cambian.
- [ ] Un usuario con Seguros_Tramitador ve la columna Prima anual con su importe en euros en la vista.
- [ ] Sin cambios en Apex, LWC, permisos ni otras vistas.

## Decisiones
- 

## Resultado
Rama `feature/DR-0020-prima-anual-vista-90-dias`.
