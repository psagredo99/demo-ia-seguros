---
tipo: contexto
area: Pólizas y siniestros
actualizado: 2026-12-16
---
# Modelo de datos

## Account · Asegurado
El tomador de las pólizas. Su ficha muestra la vista 360 (`resumenAsegurado`).
En la org de demos hay cuentas de otras demos: un asegurado es una `Account` **con pólizas** (ver [[Entorno de demo]]).

## Poliza__c · Póliza
| Campo | Notas |
|---|---|
| `Name` | Autonumérico `POL-000000` |
| `Asegurado__c` | Lookup a Account |
| `Mediador__c` | Lookup a Mediador__c |
| `Ramo__c` | Auto · Hogar · Salud · Vida · Decesos |
| `Estado__c` | En vigor · Suspendida · Anulada · Vencida |
| `FechaEfecto__c`, `FechaVencimiento__c` | Vigencia anual. Regla: vencimiento posterior a efecto |
| `PrimaAnual__c`, `CapitalAsegurado__c` | En euros |
| `FormaPago__c` | Anual · Semestral · Trimestral · Mensual |

## Siniestro__c · Siniestro
| Campo | Notas |
|---|---|
| `Name` | Autonumérico `SIN-000000` |
| `Poliza__c` | Obligatoria (regla de validación) |
| `Tipo__c` | Colisión · Robo · Daños por agua · Incendio · Responsabilidad civil · Asistencia sanitaria · Fallecimiento |
| `Estado__c` | **Abiertos:** Abierto · En peritación · Aceptado. **Finales:** Rechazado · Pagado · Cerrado |
| `Prioridad__c` | Alta · Media · Baja, según importe (`UmbralPrioridad__mdt`) |
| `FechaOcurrencia__c` | Dentro de la vigencia de la póliza (regla de validación) |
| `FechaDeclaracion__c` | No anterior a la ocurrencia; por defecto, hoy |
| `ImporteReclamado__c`, `ImporteReservado__c` | En euros |

## Mediador__c · Mediador
`Codigo__c` (único), `Canal__c` (Agente exclusivo · Corredor · Oficina · Digital), `Email__c`, `Activo__c`. **No es un usuario de Salesforce**: el usuario que gestiona la póliza es su `Owner`.

## Accion_Comercial__c · Acción comercial
Oferta de una campaña a un asegurado sobre una póliza; se ve en la ficha del cliente. **No usamos CampaignMember** (una pertenencia por persona y campaña). En producción la crearía la activación de campañas.
| Campo | Notas |
|---|---|
| `Name` | Autonumérico `AC-000000` |
| `Asegurado__c`, `Poliza__c` | Lookups a Account y Poliza__c |
| `ClaveMiembro__c` | `TIPOLOGÍA-PÓLIZA`. External ID único: un reenvío actualiza, no duplica |
| `Tipologia__c` | Renovación · Retención · Fidelización · Venta cruzada (mismo DeveloperName que en `Tipologia_Campana__mdt`) |
| `Estado__c` | **Abiertas:** Ofertado · No contactado. **Cerradas:** Contactado · Caducado · No aplica |
| `Resultado__c` | Interesado · Rechazada · Contratada. Obligatorio si Contactado (regla de validación) |
| `Prioridad__c`, `Motivo__c`, `FinVigencia__c` | Prioridad Alta · Media · Baja; motivo libre; fin de vigencia de la oferta |

El gestor que la trabaja es su `Owner`.

## Dev_Request__c · Ticket
Petición de un usuario desde la pestaña *Tickets*. Abre un issue de GitHub (label `demo-mm`) que procesa el pipeline de agentes Demo MM; los workflows devuelven aquí el estado.
| Campo | Notas |
|---|---|
| `Name` | Autonumérico `DR-0000` |
| `Type__c` | Incidencia · Propuesta de mejora (pista; la categoría real la decide el triage) |
| `Status__c` | Recibido → En revisión → Respuesta propuesta (consulta) o En desarrollo → En pruebas → Validando → Resuelto |
| `GitHub_Issue_Number__c`, `GitHub_URL__c` | Issue vinculado |
| `Resolution__c`, `Resolution_Type__c` | Respuesta propuesta o resolución al cerrar |

En *Respuesta propuesta* el usuario la **acepta** (Resuelto + issue comentado y cerrado) o la **rechaza** con motivo obligatorio (En revisión, se relanza el triage y se trata como defecto confirmado). Ficha: `Ticket_Record_Page`.

## Ayentic_Integration__c · Integración Demo MM
Última prueba de conexión por integración (hoy solo `Name` = GitHub): `Last_Test_Status__c` (ok/error) y `Last_Test_Date__c`. Sin secretos: el token va en la Named Credential `GitHub_API`. Jira, ServiceNow, Slack y Azure DevOps se muestran como "Disponible", sin configuración guardada.

## Configuración
- `UmbralPrioridad__mdt`: Alta ≥ 10.000 €, Media ≥ 2.000 €, resto Baja.
- `GitHub_Config__mdt`: repositorio y label donde el panel abre los issues.
- `Tipologia_Campana__mdt`: por tipología, canal de activación, estado inicial y prioridad por defecto. Renovación (Service, Media) · Retención (Service, Alta) · Fidelización (Marketing Cloud, Baja) · Venta cruzada (Service, Media).
- **Reglas del pipeline Demo MM: `.github/demo-mm.json` en el repositorio** (fuente de verdad, se cambian por PR). `Ayentic_Config__c` (Custom Setting jerárquica, registro de la organización) es su **espejo de solo lectura**: lo escribe el workflow `demo-mm-config-sync` y lo muestra la pestaña *Config Ticketing*.

| Campo | Clave en `demo-mm.json` | Notas |
|---|---|---|
| `Scoring_Threshold__c` | `umbralAsistido` | Score 1-5 desde el que un bug o mejora va a modo asistido (por defecto 4) |
| `Default_Model__c` | `modeloDesarrollo` | Diseño y desarrollo (`claude-opus-5-5` o `claude-sonnet-5-5`) |
| `Triage_Model__c` | `modeloTriage` | Triage y agentes ligeros |
| `Auto_Escalate__c` | `autoEscalado` | Desactivado = todo bug o mejora a modo asistido |
| `Advisor_Enabled__c`, `Advisor_Model__c` | `advisor.activo`, `advisor.modelo` | Advisor de la decisión; inactivo = decide Sonnet solo |
| `Last_Sync__c`, `Commit_SHA__c` | — | Fecha de la sincronización y SHA corto del commit. Vacío = nunca sincronizado |

## Mapa del código
- `PolizaEstado`, `SiniestroEstado` — valores de estado
- `UmbralPrioridadConfig` — lectura de los umbrales
- `PolizaSelector`, `SiniestroSelector` — todas las SOQL
- `SiniestroTrigger` → `SiniestroTriggerHandler` — reglas de alta y cambio de siniestros
- `ResumenAseguradoController` → LWC `resumenAsegurado` — vista 360 del asegurado
- `ClaudeChatController` + `ClaudeChatHerramientas` → LWC `claudeChat` — asistente con IA para funcionales (solo lectura: sin DML, consultas en `USER_MODE`)
- `TicketController` → `TicketService` → `GitHubService` (+ `GitHubConfig`, `DevRequestSelector`, `TicketEstado`) → LWC `ticketPanel` — panel de tickets del pipeline Demo MM
- LWC `devRequestBanner` + `ticketResolution` — ficha del ticket (camino, issue, aceptar o rechazar la respuesta); `ticketResolution` también dentro de `ticketPanel`
- `AyenticAdminController` → `AyenticConfig` (lee el espejo de `Ayentic_Config__c`) y `AyenticAdminService` (+ `AyenticIntegrationSelector`: prueba de GitHub) → LWC `ayenticAdminPanel` — pestaña *Config Ticketing*, solo lectura
- `c/ayenticUi` (estados y tipos de ticket, carga de la fuente) y `c/ayenticStyles` (estilo daisyUI 5 con tema Ayesa en CSS) — módulos LWC comunes; fuente Montserrat en el recurso estático `Montserrat`

## Permisos
| Permission set | Quién | Acceso |
|---|---|---|
| `Seguros_Tramitador` | Tramitadores | Completo |
| `Seguros_Consulta` | Consulta | Solo lectura |
| `Asistente_IA` | Quien usa el asistente | Llamadas a la API de Claude |
| `Tickets_Ayentic` | Quien abre tickets | Pestaña *Tickets* y llamadas a GitHub |
| `Ayentic_Admin` | Administrador del pipeline | Pestaña *Config Ticketing* (solo lectura) y prueba de GitHub |
| `Demo_Studio` | Preventa | App *Demo Studio*: perfiles de marca del cliente (proyecto aparte, no de esta demo) |
