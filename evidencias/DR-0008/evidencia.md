### DR-0008 · Importe de siniestros en la ficha del asegurado

`dev` · tramitadora · 2026-12-02 · `4f37584` · **PASS**

**1. La columna Importe (€) de Siniestros abiertos muestra el importe reclamado** · UI + SOQL · ✅

Raúl Gutiérrez Navarro: SIN-000156 17.713, SIN-000052 12.105, SIN-000053 13.082; coincide con `ImporteReclamado__c`.

![Tabla de siniestros con importe](tramitadora-siniestros-importe.png)

**2. El resto de columnas y la tabla de pólizas no cambian** · UI · ✅

Siniestro, Tipo, Estado y Prioridad con valor; pólizas POL-000116 y POL-000118 correctas.
