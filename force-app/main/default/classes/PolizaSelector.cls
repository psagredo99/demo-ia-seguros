/**
 * Único punto de acceso SOQL a Poliza__c.
 */
public inherited sharing class PolizaSelector {
    /**
     * Pólizas en vigor de un asegurado, para la vista del tramitador.
     * @param aseguradoId Id de la cuenta
     * @return pólizas en vigor, por fecha de vencimiento
     */
    public List<Poliza__c> selectVigentesByAsegurado(Id aseguradoId) {
        String enVigor = PolizaEstado.EN_VIGOR;
        return [
            SELECT Id, Name, toLabel(Ramo__c), FechaVencimiento__c, PrimaAnual__c, Mediador__r.Name
            FROM Poliza__c
            WHERE Asegurado__c = :aseguradoId AND Estado__c = :enVigor
            WITH USER_MODE
            ORDER BY FechaVencimiento__c ASC
        ];
    }

    /**
     * Pólizas en vigor que vencen antes de una fecha, para los ejemplos de ticket (TicketEjemplo).
     * @param hasta fecha límite de vencimiento
     * @return hasta 20 pólizas con su asegurado
     */
    public List<Poliza__c> selectVigentesQueVencenAntesDe(Date hasta) {
        String enVigor = PolizaEstado.EN_VIGOR;
        return [
            SELECT Id, Name, toLabel(Ramo__c), FechaVencimiento__c, PrimaAnual__c, Asegurado__c, Asegurado__r.Name
            FROM Poliza__c
            WHERE Estado__c = :enVigor AND FechaVencimiento__c >= TODAY AND FechaVencimiento__c <= :hasta
            WITH USER_MODE
            ORDER BY FechaVencimiento__c ASC
            LIMIT 20
        ];
    }
}
