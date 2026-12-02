# Validación DR-0006 (PR #10, issue #9) — NO CONCLUYENTE

**Despliegue en demo-dev:** no completado.
`demo-mm-deploy-pr.sh` → `SourceConflictError: 1 conflict detected`
(CustomMetadata `UmbralPrioridad.Media`, el registro de la org difiere del seguimiento de origen).

**Decisión (modo CI, opción por defecto):** el conflicto es de estado de la org, no un defecto del cambio.
Forzar el despliegue con `--ignore-conflicts` sobrescribiría el valor de la org; esa acción fue denegada por el
clasificador de permisos y no se ha eludido. No se hizo vuelta de corrección (no hay defecto de código que arreglar)
ni prueba de UI (el umbral desplegado no es el de la PR), ni guía Word.

**Pendiente para una persona:** revisar el valor actual de `UmbralPrioridad.Media` en demo-dev y desplegar
con `--ignore-conflicts` si procede; después relanzar la validación.
Criterio a probar: SIN-000020 (1.840 €) debe quedar con prioridad Media.
