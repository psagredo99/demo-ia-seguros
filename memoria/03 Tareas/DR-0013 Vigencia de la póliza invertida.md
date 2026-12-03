---
tipo: tarea
ticket: DR-0013
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/19
actualizado: 2026-12-02
---
# DR-0013 · Vigencia de la póliza invertida

## Contexto
Incidencia: en la ficha de la póliza, la tarjeta "Vigencia de la póliza" (LWC `vigenciaPoliza`, commit `6201e1c`) muestra POL-000341 como "Vencida · Venció hace 236 días", cuando está En vigor y vence el 26/7/2027. La causa es el getter `diasRestantes` de `vigenciaPoliza.js`: calcula `hoy - vencimiento` (signo invertido) en lugar de `vencimiento - hoy`, así que la insignia, el texto del plazo y el color de la barra salen al revés en todas las pólizas. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Faltan datos o permisos?* → No: POL-000341 tiene estado y fechas correctos y quien reporta tiene acceso completo (triage, `fuentes.md`).
- *¿Se sustituye el literal `'Anulada'` por `PolizaEstado`?* → No: `PolizaEstado.ANULADA` es Apex y el LWC no tiene constante equivalente; crearla no se pide. Mejora fuera de alcance.
- *¿Se corrige el plural en "Vence en 1 días"?* → No: el ticket pide corregir el cálculo y el texto no se toca. Mejora fuera de alcance.
- *¿Se mueve el aviso de 30 días a Custom Metadata?* → No: no se pide.

## Spec · criterios de aceptación
- [x] `diasRestantes` devuelve `Math.round((this.vencimiento - this.hoy) / DIA)`.
- [x] POL-000341 muestra "En vigor", "Vence en N días" y la barra en azul.
- [x] Una póliza vencida muestra "Vencida", "Venció hace N días" y la barra en rojo.
- [x] Una póliza que vence en 30 días o menos muestra "Renovación próxima" y la barra en ámbar ("Vence hoy" si vence hoy).
- [x] Una póliza Anulada sigue mostrando "Anulada" sin texto de plazo.
- [x] Sin cambios en el resto del componente, Apex, metadatos ni permisos.

## Decisiones
- Corrección mínima de una línea (signo de `diasRestantes`); `situacion`, `textoPlazo` y `claseBarra` quedan bien sin tocarlos.
- Literal `'Anulada'` y singular de "día" fuera de alcance (no pedidos).
- Admin y unit-testing saltados: cambio en un LWC sin tests jest.

## Resultado
- **Componente:** LWC `vigenciaPoliza`, getter `diasRestantes` (signo corregido a `vencimiento - hoy`). Commit `6161284`. Sin cambios en Apex, metadatos ni permisos.
- **Tests:** sin tests Apex (cambio solo en LWC, sin jest).
- **Review:** APROBADO.
- **Origen:** issue #19, ticket DR-0013, PR #20 (borrador).
- **Validación pendiente** en la ficha con pólizas vencida, en vigor, a 30 días o menos y anulada. Los criterios de plazo y color se marcan por el código; falta comprobarlos en pantalla.
- **Mejoras fuera de alcance:** literal `'Anulada'` en el LWC, umbral de 30 días fijo en el LWC (debería ir en Custom Metadata) y plural "1 días".
- **Regresión:** el commit `2c62f31` reintrodujo el defecto; se corrigió en [[DR-0015 Regresión de la vigencia de la póliza]].
