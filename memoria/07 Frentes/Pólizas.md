---
tipo: frente
area: Pólizas
estado: activo
actualizado: 2026-12-16
---
# Frente · Pólizas

## Estado
- POL-03 Modelo de pólizas y vista 360 — **hecho**
- [[SIN-04 Alta de siniestro]] — **hecho**
- AC-01 Acción comercial en la ficha del cliente y tipologías de campaña — **hecho**
- [[DR-0008 Importe de siniestros en la ficha]] — **hecho**
- POL-12 Acción comercial de renovación — **pendiente**

## Decisiones
- **2026-11-18** · Las reglas que cambian por ramo van en Custom Metadata, no en el código.
- **2026-11-20** · Rechazado, Pagado y Cerrado son estados finales de siniestro.
- **2026-11-24** · Los avisos para el equipo se asignan al gestor de la póliza (propietario del registro), no al mediador.
- **2026-11-26** · Las acciones de campaña van en un objeto propio (`Accion_Comercial__c`), no en CampaignMember: un asegurado puede tener varias acciones de la misma campaña, una por póliza.
- **2026-11-26** · Una acción se identifica por su clave de miembro (`TIPOLOGÍA-PÓLIZA`): un reenvío actualiza, nunca duplica.
- **2026-11-27** · Los parámetros de cada tipología (canal, estado inicial, prioridad por defecto) van en `Tipologia_Campana__mdt`. Nada de lógica específica por campaña: dar de alta una tipología es configurar.
- **2026-12-01** · El asistente IA pasa a ser el chat `claudeChat` reutilizado de otro proyecto y adaptado a seguros (sustituye a `asistenteFuncional`). Sigue siendo de solo lectura: sin DML y consultas en `USER_MODE`.
- **2026-12-01** · Los tickets de los usuarios entran por la pestaña *Tickets* y los procesa el pipeline Demo MM: el triage se apoya en esta memoria y la documentación de cada ticket es su nota en `03 Tareas`.
- **2026-12-01** · Las reglas del pipeline viven en GitHub (`.github/demo-mm.json`), se cambian por PR; Salesforce muestra un espejo de solo lectura.
- **2026-12-02** · DR-0008: la columna Importe (€) de siniestros en la ficha del asegurado lee `ImporteReclamado__c`; era una errata del refactor de columnas, sin cambios de datos ni permisos.
- **2026-12-02** · DR-0013: la tarjeta de vigencia calculaba los días con el signo invertido; se corrige `diasRestantes` (`vencimiento - hoy`) sin tocar el resto del componente.
- **2026-12-02** · DR-0013: quedan fuera de alcance el literal `'Anulada'`, el umbral de 30 días fijo en el LWC y el plural "1 días".
- **2026-12-03** · La validación de usuario (`demo-mm-validate`) prueba con dos usuarios: el admin solo prepara datos y el usuario espejo (`demo-espejo`) ejecuta los criterios con el perfil, el rol y los permission sets de quien reporta (`demo-mm-espejo.sh`). Sin licencias Salesforce libres en `demo-dev`, un perfil de licencia Salesforce se queda en Usuario de Platform estándar y la evidencia lo dice. Los roles de muestra de la scratch org (CEO, CFO…) no se pueden asignar a nadie: para probar sharing por rol hay que crear roles propios.
- **2026-12-03** · Acceso a registros en la validación: con OWD público no hay sharing que copiar, así que no se replican grupos ni shares (cuando el modelo pase a privado, se añadirán). Se compara `UserRecordAccess` de quien reporta y del espejo sobre los registros citados (`demo-mm-acceso.sh`); si no coincide, los criterios afectados son NO CONCLUYENTE. `UserRecordAccess` refleja también los permisos de objeto, así que detecta permission sets que no se pudieron copiar.
- **2026-12-09** · DR-0020: la vista `Vencen_en_90_dias` muestra `PrimaAnual__c` tras `FechaVencimiento__c` (la petición no fijaba posición); sin cambios de permisos, ya hay FLS en Tramitador y Consulta.

## POL-12 · Petición de negocio
> «Se nos pasan renovaciones. Queremos que cada noche, cuando una póliza entre en su ventana de renovación, aparezca en la ficha del asegurado una acción comercial de renovación para que el gestor la trabaje. La antelación no es la misma en todos los ramos, y si la póliza tiene siniestros abiertos hay que revisarla antes de ofrecer la renovación.»

## Dudas abiertas (POL-12)
- ¿Qué estados de póliza entran?
- Antelación por ramo y valor por defecto.
- ¿Con qué estado, prioridad y fin de vigencia nace la acción? ¿Cambia si hay siniestros abiertos?
- ¿Qué pasa si el asegurado ya tiene una acción de renovación para esa póliza?
- ¿Cuándo se ejecuta y con qué volumen?
- **2026-12-16** · La demo pasa de la scratch `demo-dev` a la org compartida de demos `AYESA_DEMOS` ([[Entorno de demo]]). En CI conserva el alias `demo-dev`.
- **2026-12-16** · En la org compartida no se despliegan el tema activo ni el `Account Layout`, y se despliega con `NoTestRun`: es producción y la comparten otras demos. Los tests afectados se corren después del deploy, informativos.
- **2026-12-16** · La validación de usuario no abre el navegador en la org de demos (guarda de sf-ui-skills para producción): resultado NO CONCLUYENTE con el despliegue y las comprobaciones por API. No se esquiva la guarda.
- **2026-12-16** · La marca (colores, logo, nombre del asistente) la pone el perfil activo de Demo Studio; los componentes la leen con `ayenticUi.cargarFuente` y `ClaudeChatController.marca()`. Sin perfil, marca Ayesa.
- **2026-12-16** · El formulario de *Tickets* tiene un botón **Autorrellenar** para las demos: `TicketController.getSampleTicket` → `TicketEjemplo` elige al azar un caso (incidencia o mejora) con pólizas y siniestros reales de la org. Solo rellena el formulario; el ticket se crea al enviarlo. Los casos están en código.
