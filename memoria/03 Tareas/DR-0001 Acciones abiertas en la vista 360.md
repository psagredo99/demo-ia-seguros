---
tipo: tarea
ticket: DR-0001
estado: en curso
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
- [ ] La vista 360 muestra el número de acciones del asegurado en estado Ofertado o No contactado.
- [ ] Muestra la acción abierta que vence antes, con tipología (etiqueta) y fecha de fin de vigencia.
- [ ] Las abiertas con fin de vigencia vacío o pasado cuentan; las vacías van al final del orden.
- [ ] Sin acciones abiertas, se muestra «No hay acciones comerciales abiertas.».
- [ ] Consultas `WITH USER_MODE`: un usuario sin acceso al objeto no ve acciones y el resto del resumen sigue cargando.
- [ ] Estados solo mediante `AccionComercialEstado`; SOQL solo en `AccionComercialSelector`.
- [ ] Tests con `TestDataFactory`, `Assert.*`, caso de 251+ registros y caso de usuario sin permiso.

## Decisiones
- 

## Resultado
Rama `feature/DR-0001-acciones-abiertas-vista-360`.
