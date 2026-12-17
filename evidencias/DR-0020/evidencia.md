### DR-0020 · Prima anual en la vista «En vigor que vencen en 90 días»

`dev` · espejo · 2026-12-09 · `5743ebc` · **PASS**

**Usuario de la prueba:** espejo de `test-jchvzkzdi8gx@example.com` · perfil Administrador del sistema (no copiado: Error (1): Se ha sobrepasado el límite de licencias - Salesforce; se mantiene Usuario de Platform estándar) · rol sin rol · permission sets: Seguros_Tramitador, Ayentic_Admin, Asistente_IA, Tickets_Ayentic
**Acceso a registros:** el issue no cita registros; no se compara.

Despliegue de la PR en demo-dev: correcto.

**1. Columna «Prima anual» tras Fecha de vencimiento y antes de Mediador, con importes en euros** · UI · ✅

![Columna Prima anual](espejo-columna-prima-anual.png)

**2. Resto de columnas y filtro intactos** (POL-000082, POL-000083, POL-000084 con 726, 779, 422) · UI · ✅

![Filas de la vista](espejo-filas-vigor-90-dias.png)

Nota: el agente no comprobó perfil/permission sets del espejo, que quedaron como los dejó el workflow.
