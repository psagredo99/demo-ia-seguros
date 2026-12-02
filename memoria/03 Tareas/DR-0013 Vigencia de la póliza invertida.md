---
tipo: tarea
ticket: DR-0013
estado: en curso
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
- [ ] `diasRestantes` devuelve `Math.round((this.vencimiento - this.hoy) / DIA)`.
- [ ] POL-000341 muestra "En vigor", "Vence en N días" y la barra en azul.
- [ ] Una póliza vencida muestra "Vencida", "Venció hace N días" y la barra en rojo.
- [ ] Una póliza que vence en 30 días o menos muestra "Renovación próxima" y la barra en ámbar ("Vence hoy" si vence hoy).
- [ ] Una póliza Anulada sigue mostrando "Anulada" sin texto de plazo.
- [ ] Sin cambios en el resto del componente, Apex, metadatos ni permisos.

## Decisiones
- Corrección mínima de una línea (signo de `diasRestantes`); `situacion`, `textoPlazo` y `claseBarra` quedan bien sin tocarlos.
- Literal `'Anulada'` y singular de "día" fuera de alcance (no pedidos).
- Admin y unit-testing saltados: cambio en un LWC sin tests jest.

## Resultado
<Se completa al final: componente, review, rama y PR.>
