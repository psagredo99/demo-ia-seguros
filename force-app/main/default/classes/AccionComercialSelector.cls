/**
 * Único punto de acceso SOQL a Accion_Comercial__c.
 */
public inherited sharing class AccionComercialSelector {
    /**
     * Número de acciones comerciales abiertas de un asegurado.
     * @param aseguradoId Id de la cuenta
     * @return acciones en estado Ofertado o No contactado visibles para el usuario
     */
    public Integer countAbiertasByAsegurado(Id aseguradoId) {
        Set<String> abiertas = AccionComercialEstado.ABIERTAS;
        return [
            SELECT COUNT()
            FROM Accion_Comercial__c
            WHERE Asegurado__c = :aseguradoId AND Estado__c IN :abiertas
            WITH USER_MODE
        ];
    }

    /**
     * Acción comercial abierta que vence antes; las que no tienen fin de vigencia van al final.
     * @param aseguradoId Id de la cuenta
     * @return lista con la próxima acción abierta, o vacía si no hay ninguna
     */
    public List<Accion_Comercial__c> selectProximaAbiertaByAsegurado(Id aseguradoId) {
        Set<String> abiertas = AccionComercialEstado.ABIERTAS;
        return [
            SELECT Id, Name, toLabel(Tipologia__c), FinVigencia__c, Poliza__r.Name
            FROM Accion_Comercial__c
            WHERE Asegurado__c = :aseguradoId AND Estado__c IN :abiertas
            WITH USER_MODE
            ORDER BY FinVigencia__c ASC NULLS LAST, CreatedDate ASC
            LIMIT 1
        ];
    }
}
