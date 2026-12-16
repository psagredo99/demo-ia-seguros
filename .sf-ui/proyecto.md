# Proyecto para /probar-tarea y /documentar

Las skills y los agentes de sf-ui-skills leen este fichero entero y lo pasan en cada brief. Es todo lo que tienen
del proyecto. Mini CRM de seguros (demo Demo MM para Mutua Madrileña); datos ficticios.

## Entornos

| Entorno | Alias de admin | clientId de la ECA | Idioma | Extensiones |
| ------- | -------------- | ------------------ | ------ | ----------- |
| dev     | demo-dev       | 3MVG9JJwBBbcN47K3JmFspt_lJrx5.QlDCwYd_gRy8qz6P5IM077BAj34yubP1amf7Wfdypf6s0dsQ0_Z7KBl | es | — |

- **Clave JWT**: `~/.sf-ui/demo-ia-seguros/jwt.key`, fuera del repo. El certificado público, `jwt.crt`, al lado.
- **En CI** (workflow `demo-mm-validate`) la clave sale del secreto `SFUI_JWT_KEY` y se escribe en esa misma ruta.
- **Prefijo** de la metadata de pruebas (ECA y permission set): `MM`.
- **Por defecto**: `dev`.
- **Versión de la API**: `68.0`.
- Desde 2026-12-16 el entorno `dev` es la org compartida de demos AYESA_DEMOS (`at1797423645134.my.salesforce.com`):
  en CI el secreto `SFDX_AUTH_URL` la autentica con el alias `demo-dev`; en local, `AYESA_DEMOS`. Es una org de
  **producción** (trial Enterprise, `IsSandbox = false`): la guarda de sf-ui-skills no abre el navegador en ella.
- Antes, `demo-dev` era una **scratch org** (`IsSandbox = true`, dominio `.scratch.my.salesforce.com`), no un sandbox: no hay
  producción detrás. `demo-uat` no se usa para pruebas de navegador.

## Usuarios modelo

| Rol         | Username                                       | Perfil                                          | Cuándo usarlo |
| ----------- | ---------------------------------------------- | ----------------------------------------------- | ------------- |
| tramitadora | lmartin@seguros.at1797423645134.demo           | Usuario estándar + PS `Seguros_Tramitador`      | Por defecto. La HU habla de «gestor», «tramitador» o de trabajar pólizas, siniestros o acciones comerciales. Laura Martín: crea y edita asegurados, pólizas, siniestros y acciones comerciales; crea tickets. |
| consulta    | cruiz@seguros.at1797423645134.demo             | Usuario de Platform estándar + PS `Seguros_Consulta` | Para comprobar que un perfil de **solo lectura** ve los datos pero no puede crear ni editar (pruebas negativas de permisos). Carlos Ruiz. |
| espejo      | espejo@seguros.at1797423645134.demo            | El de quien reporta el ticket (lo copia el workflow) | **Por defecto en la validación del pipeline** (`demo-mm-validate`): antes de la prueba se le copian el perfil, el rol y los permission sets de quien reporta (`.github/scripts/demo-mm-espejo.sh`), así se prueba con su mismo acceso. No cambies su acceso durante la prueba. Licencia Platform: si quien reporta tiene un perfil de licencia Salesforce, se queda en Usuario de Platform estándar con sus permission sets (la evidencia lo indica). Usuario Espejo. |

## Desarrollo y gestor de issues

- **Rama base** para el diff: `origin/main`.
- **Gestor**: `github`. Repositorio: `psagredo99/demo-ia-seguros`. Las HU son issues con la label `demo-mm`; el
  título del ticket va en el issue y los criterios, en su cuerpo o en la nota `memoria/03 Tareas/` del ticket.
- **Etiqueta de probado**: `probado-dev`.
- **La evidencia va a la PR del ticket**: se copia `evidencia.md` y sus PNG a `evidencias/<HU>/` en la rama de la PR
  (commit propio) y se publica `evidencia.md` como comentario de la PR, con las imágenes enlazadas como
  `https://github.com/psagredo99/demo-ia-seguros/blob/<rama>/evidencias/<HU>/<captura>.png?raw=true` (se ven en
  línea para quien tenga acceso al repo). La PR la aprueba siempre una persona: la evidencia le ahorra repetir la
  prueba a mano, no la sustituye.

## Dominio

Gestores de una aseguradora que trabajan la cartera desde la ficha del asegurado. Objetos (API):

- **Asegurado** = `Account`. **Póliza** = `Poliza__c` (ramo Auto, Hogar, Salud, Vida, Decesos; estado; prima;
  fechas de efecto y vencimiento). **Siniestro** = `Siniestro__c` (abierto si está Abierto, En peritación o
  Aceptado; prioridad por importe). **Mediador** = `Mediador__c` (no es usuario).
- **Acción comercial** = `Accion_Comercial__c`: oferta de una campaña a un asegurado sobre una póliza. Tipología
  (Renovación, Retención, Fidelización, Venta cruzada; parámetros en `Tipologia_Campana__mdt`), estado (Ofertado →
  Contactado con resultado Interesado / Rechazada / Contratada · No contactado · Caducado · No aplica) y clave de
  miembro `TIPOLOGÍA-PÓLIZA` (External ID único). Se ve en la ficha del asegurado y en la pestaña *Acciones
  comerciales* (vistas Todas y Abiertas).
- **Ticket** = `Dev_Request__c`: lo crea el usuario en la pestaña *Tickets* y abre un issue en GitHub.
- App **Seguros**. Las HU dicen «gestor» o «tramitador»: rol `tramitadora`.

## Integraciones

- GitHub (tickets → issues) desde la pestaña *Tickets*: crear un ticket abre un issue real; en pruebas, no crear
  tickets salvo que la HU lo pida.
- Asistente IA (pestaña *Asistente IA*): llama a la API de Claude; no forma parte de las HU de negocio.

## Qué es MANUAL

- Los procesos nocturnos (Batch + Schedulable) no se esperan: se lanzan por API (`Database.executeBatch` en Apex
  anónimo con el admin) y después se comprueba el resultado por UI.

## Datos de prueba

- Datos de demo ya cargados: 150 asegurados, 391 pólizas, 160 siniestros, 125 acciones comerciales, 12 mediadores.
- No borrar registros existentes ni tocar los tickets DR-0000 a DR-0003. Lo que se cree en una prueba, con el prefijo
  `PRUEBA-` en el nombre o la descripción.
