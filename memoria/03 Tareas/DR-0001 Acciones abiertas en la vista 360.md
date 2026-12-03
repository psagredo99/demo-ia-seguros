---
tipo: tarea
ticket: DR-0001
estado: hecho
frente: "[[Pólizas]]"
issue: https://github.com/psagredo99/demo-ia-seguros/issues/2
actualizado: 2026-12-01
---
# DR-0001 · Acciones abiertas en la vista 360

## Contexto
La vista 360 del asegurado (`ResumenAseguradoController` → LWC `resumenAsegurado`) solo muestra pólizas en vigor y siniestros abiertos. Las acciones comerciales (`Accion_Comercial__c`) solo se ven en la ficha del cliente, así que el gestor no ve de un vistazo si hay ofertas pendientes ni cuál caduca antes. Se pide ver cuántas acciones abiertas tiene el asegurado y cuál vence antes. Notas relacionadas: [[Modelo de datos]], [[Glosario]], [[Pólizas]].

## Dudas resueltas
- *¿Qué es una acción abierta?* → Estado Ofertado o No contactado ([[Glosario]], [[Modelo de datos]]).
- *¿Cuentan las abiertas con `FinVigencia__c` vacío o ya pasado? ¿Cuál es «la que vence antes»?* → Cuentan: el criterio es solo el estado. La próxima es la de menor `FinVigencia__c` (las vencidas quedan primero); las de fecha vacía van al final (decisión por defecto del pipeline, 2026-12-01).
- *¿Hace falta trabajo de admin?* → No: objeto, campos y permisos de lectura (`Seguros_Tramitador`, `Seguros_Consulta`) ya existen.

## Spec · criterios de aceptación
- [x] La vista 360 muestra el número de acciones del asegurado en estado Ofertado o No contactado.
- [x] Muestra la acción abierta que vence antes, con tipología (etiqueta) y fecha de fin de vigencia.
- [x] Las abiertas con fin de vigencia vacío o pasado cuentan; las vacías van al final del orden.
- [x] Sin acciones abiertas, se muestra «No hay acciones comerciales abiertas.».
- [x] Consultas `WITH USER_MODE`: un usuario sin acceso al objeto no ve acciones y el resto del resumen sigue cargando.
- [x] Estados solo mediante `AccionComercialEstado`; SOQL solo en `AccionComercialSelector`.
- [x] Tests con `TestDataFactory`, `Assert.*`, caso de 251+ registros y caso de usuario sin permiso.

## Decisiones
- La próxima acción se ordena en SOQL por `FinVigencia__c ASC NULLS LAST` con `LIMIT 1`; el recuento es aparte y no depende de ese límite.
- La tipología se muestra con `toLabel`, no el valor de API.
- Sin acceso al objeto, `WITH USER_MODE` lanza `SecurityException` (no `QueryException`). El controlador captura ambas y devuelve el resumen sin acciones: el resto de la vista sigue cargando. Lo detectó el primer review.
- Los usuarios y permission sets de prueba viven en `TestDataFactory` (perfil `Standard User` con fallback), no en la clase de test.

## Resultado
Rama `feature/DR-0001-acciones-abiertas-vista-360`. Issue de origen: #2. Ticket `DR-0001`.

**Componentes**
- `AccionComercialEstado` — constantes Ofertado / No contactado (abiertas).
- `AccionComercialSelector` — SOQL `WITH USER_MODE`, `NULLS LAST`, `toLabel`.
- `ResumenAseguradoController` — `Resumen.accionesAbiertas` y `Resumen.proximaAccion`.
- LWC `resumenAsegurado` — sección de acciones abiertas.
- Sin metadata nueva (admin se saltó).

**Tests**: `ResumenAseguradoControllerTest`, 11/11 ok (validate dry-run en `demo-dev`). Incluye 251+ registros, solo lectura y usuario sin acceso. Cobertura: `ResumenAseguradoController` 86 %, `AccionComercialSelector` 100 %, `AccionComercialEstado` 100 %.

**Review**: APROBADO CON AVISOS (segunda pasada; la primera pidió cambios por la `SecurityException`).

**Avisos (no bloquean)**
- El catch de `QueryException` es amplio.
- Falta un test con una acción abierta ya vencida.
- Las aserciones de `toLabel` dependen del idioma de la org.

## Pendientes
- Posible hueco de permisos: `Seguros_Consulta` no da lectura de `Account`, así que `Poliza__c.Asegurado__c` queda oculto en `USER_MODE` con el perfil *Minimum Access*. Hoy la lectura la pone el perfil. Revisar el permission set.

