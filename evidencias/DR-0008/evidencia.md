# DR-0008 · Validación de usuario: NO CONCLUYENTE

El despliegue de la PR #13 en demo-dev falló con `SourceConflictError` (3 conflictos de source tracking en el bundle `resumenAsegurado`).
No es un defecto del código: `sf project deploy start --dry-run` del mismo bundle da Succeeded.
Reintentar con `--ignore-conflicts` (sobrescribe cambios de la org) fue denegado por el clasificador de permisos, así que no se forzó.
No se hizo la prueba de UI ni la guía Word. Para continuar: resolver los conflictos en demo-dev (o autorizar `--ignore-conflicts`) y relanzar la validación.
