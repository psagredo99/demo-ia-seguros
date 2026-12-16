---
tipo: contexto
area: Entorno
actualizado: 2026-12-16
---
# Entorno de demo

Desde el **2026-12-16** el entorno de la demo es la **org compartida de demos de Ayesa** (`AYESA_DEMOS`,
`at1797423645134.my.salesforce.com`), no una scratch org. En CI se autentica con el secreto `SFDX_AUTH_URL` y el alias
`demo-dev`; en local, con el alias `AYESA_DEMOS`. Lo que cambia:
- **Es una org de producción** (trial Enterprise, `IsSandbox = false`) y la comparten otras demos (un SDO de Salesforce
  con sus propias cuentas, usuarios, perfiles y apps). Solo es de esta demo lo de la app *Seguros*.
- **Asegurado = `Account` con pólizas.** Las demás cuentas (Acme, Edge…) son de otras demos: en consultas, filtra
  por `Id IN (SELECT Asegurado__c FROM Poliza__c)` y no las cites ni las modifiques.
- **Usuarios de la demo** (`@seguros.at1797423645134.demo`): Sergio Prieto (`sprieto`, administrador y gestor),
  Laura Martín (`lmartin`, tramitadora), Carlos Ruiz (`cruiz`, consulta, solo lectura) y Usuario Espejo (`espejo`,
  solo para la validación). Los workflows actúan como el admin de la org (`demospreventasf@ayesa-digital.com`). El
  resto de usuarios son de otras demos.
- **No se despliega** el tema activo de la org (`LightningExperience.settings`) ni el `Account Layout`: el workflow de
  deploy los quita, porque cambiarían todas las demos. La ficha 360 sale igual: la asigna la app *Seguros*.
- **Despliegues sin tests** (`NoTestRun`): en producción, con tests, se exige un 75 % por clase o se corren los tests de
  todas las demos. Los tests afectados se ejecutan después del deploy y su resultado es informativo.
- **Sin navegador en la validación**: la guarda de sf-ui-skills no abre el navegador en orgs de producción. La
  validación de usuario queda NO CONCLUYENTE con el despliegue y las comprobaciones por API como evidencia.
- **Sin UAT**: `demo-uat` (scratch) ya no existe; `demo-mm-promote` no tiene destino hasta que se cree otra org.
- **Marca del cliente** (Demo Studio, proyecto aparte en la misma org): el perfil activo en `Perfil_Demo__c` cambia
  colores, logo y nombre del asistente de `claudeChat` y del ticketing (`ayenticUi.cargarFuente`). Sin perfil activo
  se ve la marca Ayesa. No es dato de negocio del ticket.

Ver también [[Modelo de datos]] y las decisiones del frente [[Pólizas]].
