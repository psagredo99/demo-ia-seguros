---
tipo: tarea
ticket: DR-0016
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/24
actualizado: 2026-12-03
---
# DR-0016 · Regresión en la vigencia de la póliza

## Contexto
Incidencia (reporta Sergio Prieto): la ficha de POL-000132, En vigor del 03/02/2026 al 03/02/2027, muestra en la tarjeta "Vigencia de la póliza" (LWC `vigenciaPoliza`) «Vencida · Venció hace ~60 días». Es una **regresión**: [[DR-0013 Vigencia de la póliza invertida]] ya corrigió este mismo defecto (`diasRestantes = vencimiento - hoy`), y el commit `2c62f31` («Vigencia de la póliza: ajuste del cálculo de días restantes») volvió a poner `hoy - vencimiento` en el getter `diasRestantes` de `vigenciaPoliza.js`. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Faltan datos o permisos?* → No: POL-000132 tiene estado y fechas correctos y quien reporta tiene lectura de `Poliza__c` (triage, cuatro fuentes).
- *¿Se toca algo más que el signo?* → No: igual que en DR-0013, `situacion`, `textoPlazo` y `claseBarra` son correctos con el signo bueno.
- *¿Se añade un test de regresión?* → No: el proyecto no tiene jest y el cambio no afecta a Apex. Queda como mejora fuera de alcance.

## Spec · criterios de aceptación
- [x] `diasRestantes` devuelve `Math.round((this.vencimiento - this.hoy) / DIA)` (negativo si ya venció).
- [x] POL-000132 muestra "En vigor", "Vence en N días" y la barra en azul.
- [x] Una póliza vencida muestra "Vencida", "Venció hace N días" y la barra en rojo.
- [x] Una póliza que vence en 30 días o menos muestra "Renovación próxima" y la barra en ámbar ("Vence hoy" si vence hoy).
- [x] Una póliza Anulada sigue mostrando "Anulada" sin texto de plazo.
- [x] Sin cambios en el resto del componente, Apex, metadatos ni permisos.

## Decisiones
- **Fórmula correcta, por tercera vez:** `diasRestantes = vencimiento - hoy` (positivo = faltan días; negativo = vencida). No cambiarla sin revisar DR-0013 y DR-0016.
- Mismo alcance que DR-0013: literal `'Anulada'`, umbral de 30 días fijo y plural "1 días" siguen fuera de alcance.
- Admin y unit-testing saltados: cambio de una línea en un LWC sin tests jest.

## Resultado
- **Componente:** `vigenciaPoliza.js`, getter `diasRestantes` (una línea): `Math.round((this.vencimiento - this.hoy) / DIA)`. Sin cambios en Apex, metadatos ni permisos.
- **Causa:** el commit `2c62f31` reintrodujo `hoy - vencimiento`, el defecto ya corregido en [[DR-0013 Vigencia de la póliza invertida]].
- **Tests:** ninguno nuevo; admin y unit-testing saltados (sin jest ni Apex). Test de regresión jest queda como mejora fuera de alcance.
- **Review:** APROBADO, 0 hallazgos.
- **Origen:** issue #24, PR #25, ticket `DR-0016`. Rama `feature/DR-0016-regresion-vigencia`.
