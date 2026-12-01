/**
 * Reglas de Siniestro__c en before insert / before update.
 */
public with sharing class SiniestroTriggerHandler {
    /**
     * Punto de entrada único desde SiniestroTrigger.
     * @param operacion contexto del trigger
     * @param nuevos Trigger.new
     * @param anteriores Trigger.oldMap (null en inserción)
     */
    public static void handle(System.TriggerOperation operacion, List<Siniestro__c> nuevos, Map<Id, Siniestro__c> anteriores) {
        switch on operacion {
            when BEFORE_INSERT {
                beforeInsert(nuevos);
            }
            when BEFORE_UPDATE {
                beforeUpdate(nuevos, anteriores);
            }
        }
    }

    private static void beforeInsert(List<Siniestro__c> nuevos) {
        for (Siniestro__c siniestro : nuevos) {
            if (String.isBlank(siniestro.Estado__c)) {
                siniestro.Estado__c = SiniestroEstado.ABIERTO;
            }
            if (siniestro.FechaDeclaracion__c == null) {
                siniestro.FechaDeclaracion__c = Date.today();
            }
            siniestro.Prioridad__c = UmbralPrioridadConfig.prioridadPara(siniestro.ImporteReclamado__c);
        }
    }

    private static void beforeUpdate(List<Siniestro__c> nuevos, Map<Id, Siniestro__c> anteriores) {
        for (Siniestro__c siniestro : nuevos) {
            Siniestro__c anterior = anteriores.get(siniestro.Id);
            if (siniestro.Estado__c != anterior.Estado__c && SiniestroEstado.FINALES.contains(anterior.Estado__c)) {
                siniestro.Estado__c.addError('Un siniestro rechazado, pagado o cerrado no se puede reabrir.');
            }
            if (siniestro.ImporteReclamado__c != anterior.ImporteReclamado__c) {
                siniestro.Prioridad__c = UmbralPrioridadConfig.prioridadPara(siniestro.ImporteReclamado__c);
            }
        }
    }
}
