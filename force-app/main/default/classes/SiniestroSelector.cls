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
}
