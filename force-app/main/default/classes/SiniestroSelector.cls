/**
 * Único punto de acceso SOQL a Siniestro__c.
 */
public inherited sharing class SiniestroSelector {
    /**
     * Siniestros en tramitación de un asegurado.
     * @param aseguradoId Id de la cuenta
     * @return siniestros abiertos, primero los más recientes
     */
    public List<Siniestro__c> selectAbiertosByAsegurado(Id aseguradoId) {
        Set<String> abiertos = SiniestroEstado.ABIERTOS;
        return [
            SELECT Id, Name, Poliza__r.Name, toLabel(Tipo__c), toLabel(Estado__c), Prioridad__c, ImporteReclamado__c, FechaOcurrencia__c
            FROM Siniestro__c
            WHERE Poliza__r.Asegurado__c = :aseguradoId AND Estado__c IN :abiertos
            WITH USER_MODE
            ORDER BY FechaOcurrencia__c DESC
        ];
    }

    /**
     * Siniestros abiertos de mayor importe, para los ejemplos de ticket (TicketEjemplo).
     * @return hasta 20 siniestros con su póliza y asegurado
     */
    public List<Siniestro__c> selectAbiertosPorImporte() {
        Set<String> abiertos = SiniestroEstado.ABIERTOS;
        return [
            SELECT Id, Name, Prioridad__c, ImporteReclamado__c, toLabel(Tipo__c), Poliza__c, Poliza__r.Name,
                toLabel(Poliza__r.Ramo__c), Poliza__r.Asegurado__c, Poliza__r.Asegurado__r.Name
            FROM Siniestro__c
            WHERE Estado__c IN :abiertos AND ImporteReclamado__c != null
            WITH USER_MODE
            ORDER BY ImporteReclamado__c DESC
            LIMIT 20
        ];
    }
}
