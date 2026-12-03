---
tipo: tarea
ticket: DR-0003
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/5
actualizado: 2026-12-02
---
# DR-0003 · Vencen en 90 días con suspendidas

## Contexto
La lista de pólizas «Vencen en 90 días» (`Vencen_en_90_dias`) solo filtra `Estado__c = En_vigor`, así que la póliza POL-000027 (Suspendida, vence el 10/12/2026) no aparece. Se propuso como consulta («funciona como está definido»), el usuario rechazó la respuesta: las suspendidas que vencen pronto también hay que gestionarlas antes del vencimiento. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Qué estados entran?* → En vigor y Suspendida; Anulada y Vencida no. Es lo único que pide el issue (opción por defecto en modo CI).
- *¿Se renombra la lista?* → Se mantiene el nombre API `Vencen_en_90_dias` para no romper referencias; solo cambia el label.
- *apiName del valor* → `Suspendida` (verificado en `Poliza__c.Estado__c`).

## Spec · criterios de aceptación
- [x] Filtro de `Estado__c`: `equals` con `En_vigor,Suspendida`.
- [x] Se mantienen los filtros de vencimiento (hoy … +90 días) y el alcance Everything.
- [x] El nombre API sigue siendo `Vencen_en_90_dias`; label «Vencen en 90 días (vigor y suspendidas)» (39 caracteres; el máximo de `Name` en una list view es 40).
- [x] `Estado__c` se añade a las columnas.
- [x] POL-000027 aparece en la lista; las Anuladas y Vencidas no.
- [x] Sin cambios en Apex, LWC ni permisos.

## Decisiones
- 2026-12-01 · La lista de vencimientos incluye las pólizas Suspendidas, además de las En vigor.
- 2026-12-01 · Se mantiene el nombre API; el label describe el nuevo criterio y se añade la columna `Estado__c` para distinguir ambos casos.
- 2026-12-01 · Solo metadata: developer y unit-testing se saltaron (sin Apex que probar). Los estados van en el filtro de la list view, no en código, así que no aplica `PolizaEstado`.
- 2026-12-02 · El label original (47 caracteres) superaba el máximo de 40 de la list view y fallaba el deploy en demo-dev; pasa a «Vencen en 90 días (vigor y suspendidas)» (39). Nombre API, filtros y columnas sin cambios.

## Resultado
- Componente: list view `Poliza__c.Vencen_en_90_dias` (filtro `Estado__c` = `En_vigor,Suspendida`, columna `Estado__c` tras `Ramo__c`, label nuevo). Filtros de fecha y alcance intactos.
- Sin cambios en Apex, LWC ni permisos; sin tests nuevos.
- Code review: **APROBADO** (0 críticos, 0 avisos). Sugerencia: validar con `--dry-run` antes de promover a UAT.
- Verificación en demo-dev: POL-000027 (Suspendida, vence 2026-12-10) entra en el filtro.
- Origen: issue #5 · ticket DR-0003 · PR #6 (borrador). Pendiente de merge humano y deploy DEV.
