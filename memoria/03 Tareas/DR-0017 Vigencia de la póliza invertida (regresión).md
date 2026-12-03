---
tipo: tarea
ticket: DR-0017
estado: en curso
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/26
actualizado: 2026-12-03
---
# DR-0017 · Vigencia de la póliza invertida (regresión)

## Contexto
Incidencia: la tarjeta "Vigencia de la póliza" (LWC `vigenciaPoliza`) muestra POL-000132 como "Vencida" («venció hace unos 60 días») cuando está En vigor y vence el 03/02/2027. Es una regresión de [[DR-0013 Vigencia de la póliza invertida]]: el commit `2c62f31` ("ajuste del cálculo de días restantes") volvió a poner `hoy - vencimiento` en el getter `diasRestantes`, así que la insignia, el texto del plazo y el color de la barra salen al revés en todas las pólizas. Datos y permisos correctos (triage). Notas relacionadas: [[Modelo de datos]], [[Pólizas]].

## Dudas resueltas
- *¿Faltan datos o permisos?* → No: POL-000132 tiene estado y fechas correctos (triage, `fuentes.md`).
- *¿Se revisan el literal `'Anulada'`, el umbral de 30 días o el plural "1 días"?* → No: siguen fuera de alcance, como se decidió en DR-0013.
- *¿Se añade un test jest para que no vuelva a pasar?* → No se pide; decisión conservadora en CI: fuera de alcance, se anota como mejora recomendada.

## Spec · criterios de aceptación
- [ ] `diasRestantes` devuelve `Math.round((this.vencimiento - this.hoy) / DIA)`.
- [ ] POL-000132 muestra "En vigor", "Vence en N días" y la barra en azul.
- [ ] Una póliza vencida muestra "Vencida", "Venció hace N días" y la barra en rojo.
- [ ] Una póliza que vence en 30 días o menos muestra "Renovación próxima" y la barra en ámbar ("Vence hoy" si vence hoy).
- [ ] Una póliza Anulada sigue mostrando "Anulada" sin texto de plazo.
- [ ] Sin cambios en el resto del componente, Apex, metadatos ni permisos.

## Decisiones
- 

## Resultado
