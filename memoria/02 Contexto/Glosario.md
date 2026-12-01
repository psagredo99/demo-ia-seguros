---
tipo: glosario
actualizado: 2026-12-01
---
# Glosario

| Término | Definición |
|---|---|
| **Asegurado / tomador** | Cliente que contrata la póliza (Account) |
| **Póliza** | Contrato de seguro con vigencia anual (`Poliza__c`) |
| **Ramo** | Línea de negocio: Auto, Hogar, Salud, Vida, Decesos |
| **Vigencia** | Periodo entre la fecha de efecto y la de vencimiento |
| **Prima** | Importe anual que paga el asegurado |
| **Mediador** | Agente o corredor que comercializa la póliza; no es usuario de Salesforce |
| **Gestor de la póliza** | Usuario de Salesforce propietario del registro (`OwnerId`) |
| **Siniestro** | Hecho cubierto que declara el asegurado (`Siniestro__c`) |
| **Siniestro abierto** | En estado Abierto, En peritación o Aceptado |
| **Reserva** | Importe que se provisiona para pagar un siniestro aceptado |
| **Renovación** | Prórroga de la póliza al llegar su vencimiento |
| **Ventana de renovación** | Días antes del vencimiento en los que se ofrece la renovación; depende del ramo |
| **Tipología de campaña** | Familia de campañas: Renovación, Retención, Fidelización, Venta cruzada. Sus parámetros están en `Tipologia_Campana__mdt` |
| **Acción comercial** | Oferta de una campaña a un asegurado sobre una póliza (`Accion_Comercial__c`). El gestor la trabaja desde la ficha del cliente. En producción la crea la activación de campañas |
| **Clave de miembro** | `TIPOLOGÍA-PÓLIZA` (p. ej. `RENOVACION-POL-000012`). Identifica la acción sin duplicados (External ID único) |
| **Estados de la acción** | Ofertado → Contactado (con resultado: Interesado, Rechazada o Contratada) · No contactado · Caducado · No aplica |
