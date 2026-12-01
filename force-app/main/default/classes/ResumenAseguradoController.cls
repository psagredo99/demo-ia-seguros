/**
 * Controlador de la vista 360 del asegurado (LWC resumenAsegurado).
 */
public with sharing class ResumenAseguradoController {
    /** Pólizas en vigor, siniestros abiertos y acciones comerciales abiertas de un asegurado. */
    public class Resumen {
        @AuraEnabled public List<Poliza__c> polizas;
        @AuraEnabled public List<Siniestro__c> siniestros;
        /** Número de acciones comerciales abiertas (0 si no hay o el usuario no tiene acceso). */
        @AuraEnabled public Integer accionesAbiertas;
        /** Acción comercial abierta que vence antes (null si no hay o el usuario no tiene acceso). */
        @AuraEnabled public Accion_Comercial__c proximaAccion;
    }

    /**
     * Resumen del asegurado.
     * @param aseguradoId Id de la cuenta
     * @return pólizas en vigor, siniestros abiertos y acciones comerciales abiertas
     */
    @AuraEnabled(cacheable=true)
    public static Resumen getResumen(Id aseguradoId) {
        Resumen resumen = new Resumen();
        resumen.polizas = new PolizaSelector().selectVigentesByAsegurado(aseguradoId);
        resumen.siniestros = new SiniestroSelector().selectAbiertosByAsegurado(aseguradoId);
        cargarAcciones(resumen, aseguradoId);
        return resumen;
    }

    /**
     * Rellena la sección de acciones comerciales. Sin acceso al objeto (USER_MODE) la sección queda
     * vacía y el resto del resumen sigue cargando.
     * @param resumen resumen que se completa
     * @param aseguradoId Id de la cuenta
     */
    private static void cargarAcciones(Resumen resumen, Id aseguradoId) {
        resumen.accionesAbiertas = 0;
        resumen.proximaAccion = null;
        try {
            AccionComercialSelector selector = new AccionComercialSelector();
            Integer abiertas = selector.countAbiertasByAsegurado(aseguradoId);
            if (abiertas > 0) {
                List<Accion_Comercial__c> proximas = selector.selectProximaAbiertaByAsegurado(aseguradoId);
                resumen.accionesAbiertas = abiertas;
                resumen.proximaAccion = proximas.isEmpty() ? null : proximas[0];
            }
        } catch (SecurityException e) {
            // USER_MODE sin acceso al objeto o a un campo: la sección queda vacía.
            resumen.accionesAbiertas = 0;
            resumen.proximaAccion = null;
        } catch (QueryException e) {
            resumen.accionesAbiertas = 0;
            resumen.proximaAccion = null;
        }
    }
}
