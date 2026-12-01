/**
 * Controlador de la vista 360 del asegurado (LWC resumenAsegurado).
 */
public with sharing class ResumenAseguradoController {
    /** Pólizas en vigor y siniestros abiertos de un asegurado. */
    public class Resumen {
        @AuraEnabled public List<Poliza__c> polizas;
        @AuraEnabled public List<Siniestro__c> siniestros;
    }

    /**
     * Resumen del asegurado.
     * @param aseguradoId Id de la cuenta
     * @return pólizas en vigor y siniestros abiertos
     */
    @AuraEnabled(cacheable=true)
    public static Resumen getResumen(Id aseguradoId) {
        Resumen resumen = new Resumen();
        resumen.polizas = new PolizaSelector().selectVigentesByAsegurado(aseguradoId);
        resumen.siniestros = new SiniestroSelector().selectAbiertosByAsegurado(aseguradoId);
        return resumen;
    }
}
