---
tipo: tarea
ticket: DR-0015
estado: en curso
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/22
actualizado: 2026-12-03
---
# DR-0015 · Regresión de la vigencia de la póliza

## Contexto
Incidencia: en la ficha de la póliza, la tarjeta "Vigencia de la póliza" (LWC `vigenciaPoliza`) muestra POL-000132 como "Vencida · Venció hace ~60 días", cuando está En vigor y vence el 03/02/2027. Es el mismo defecto que corrigió [[DR-0013 Vigencia de la póliza invertida]] (commit `6161284`): el commit `2c62f31` ("Vigencia de la póliza: ajuste del cálculo de días restantes") volvió a dejar el getter `diasRestantes` como `hoy - vencimiento`, así que la insignia, el texto del plazo y el color de la barra salen al revés en todas las pólizas. Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Faltan datos o permisos?* → No: POL-000132 tiene estado y fechas correctos y quien reporta tiene acceso completo por perfil y permission sets (triage, `fuentes.md`).
- *¿Se añaden tests jest al componente para evitar otra regresión?* → No: no se pide y el pipeline salta unit-testing. Se deja anotado como mejora (decisión conservadora en CI).
- *¿Se tratan ahora el literal `'Anulada'`, el umbral de 30 días fijo y el plural "1 días"?* → No: siguen fuera de alcance, como en DR-0013.

## Spec · criterios de aceptación
- [ ] `diasRestantes` devuelve `Math.round((this.vencimiento - this.hoy) / DIA)`.
- [ ] POL-000132 muestra "En vigor", "Vence en N días" y la barra en azul.
- [ ] Una póliza vencida muestra "Vencida", "Venció hace N días" y la barra en rojo.
- [ ] Una póliza que vence en 30 días o menos muestra "Renovación próxima" y la barra en ámbar ("Vence hoy" si vence hoy).
- [ ] Una póliza Anulada sigue mostrando "Anulada" sin texto de plazo.
- [ ] Sin cambios en el resto del componente, Apex, metadatos ni permisos.

## Decisiones
- Corrección mínima de una línea (signo de `diasRestantes`), igual que en DR-0013.

## Resultado
<Pendiente: componentes, tests y veredicto del review. Rama `feature/DR-0015-vigencia-poliza-regresion`.>
