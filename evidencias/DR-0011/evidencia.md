### DR-0011 · Tipo de siniestros en la ficha del asegurado

`dev` · tramitadora · 2026-12-02 · `3d2eb30` · **PASS**

**1. La columna Tipo de «Siniestros abiertos» muestra el tipo de cada siniestro** · UI · ✅

![Columna Tipo con Robo y Colisión](tramitadora-siniestros-abiertos-tipo.png)

**2. Siniestro, Estado, Prioridad e Importe siguen mostrándose** · UI · ✅

**Nota:** durante la generación de la guía, la org `demo-dev` apareció con el LWC antiguo (`TipoSiniestro`, columna vacía); no se averiguó qué lo revirtió. Se repitió el despliegue de la PR (`demo-mm-deploy-pr.sh`, correcto) y la columna volvió a mostrar el tipo (Colisión, Fallecimiento; Robo en la primera comprobación). Sin cambios de código.
