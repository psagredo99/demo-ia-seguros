---
tipo: tarea
ticket: DR-0003
estado: en curso
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/5
actualizado: 2026-12-01
---
# DR-0003 · Vencen en 90 días con suspendidas

## Contexto
La lista de pólizas «Vencen en 90 días» (`Vencen_en_90_dias`) solo filtra `Estado__c = En_vigor`, así que la póliza POL-000027 (Suspendida, vence el 10/12/2026) no aparece. Se propuso como consulta («funciona como está definido»), el usuario rechazó la respuesta: las suspendidas que vencen pronto también hay que gestionarlas antes del vencimiento. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Qué estados entran?* → En vigor y Suspendida; Anulada y Vencida no. Es lo único que pide el issue (opción por defecto en modo CI).
- *¿Se renombra la lista?* → Se mantiene el nombre API `Vencen_en_90_dias` para no romper referencias; solo cambia el label.
- *apiName del valor* → `Suspendida` (verificado en `Poliza__c.Estado__c`).

## Spec · criterios de aceptación
- [ ] Filtro de `Estado__c`: `equals` con `En_vigor,Suspendida`.
- [ ] Se mantienen los filtros de vencimiento (hoy … +90 días) y el alcance Everything.
- [ ] El nombre API sigue siendo `Vencen_en_90_dias`; label «En vigor o suspendidas que vencen en 90 días».
- [ ] `Estado__c` se añade a las columnas.
- [ ] POL-000027 aparece en la lista; las Anuladas y Vencidas no.
- [ ] Sin cambios en Apex, LWC ni permisos.

## Decisiones
- 2026-12-01 · La lista de vencimientos incluye las pólizas Suspendidas, además de las En vigor.

## Resultado
Rama `feature/DR-0003-vencen-90d-suspendidas`. Pendiente de admin, review y documentación.
