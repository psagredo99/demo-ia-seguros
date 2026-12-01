@IsTest
private class SiniestroTriggerHandlerTest {
    @IsTest
    static void altaPoneEstadoFechaYPrioridad() {
        Account asegurado = TestDataFactory.crearAsegurado();
        Poliza__c poliza = TestDataFactory.construirPolizas(1, asegurado.Id, 'Hogar', 100)[0];
        insert poliza;
        List<Siniestro__c> siniestros = new List<Siniestro__c>();
        for (Integer i = 0; i < 251; i++) {
            siniestros.add(TestDataFactory.construirSiniestro(poliza.Id, 15000));
        }

        Test.startTest();
        insert siniestros;
        Test.stopTest();

        for (Siniestro__c s : [SELECT Estado__c, FechaDeclaracion__c, Prioridad__c FROM Siniestro__c]) {
            Assert.areEqual(SiniestroEstado.ABIERTO, s.Estado__c);
            Assert.areEqual(Date.today(), s.FechaDeclaracion__c);
            Assert.areEqual('Alta', s.Prioridad__c);
        }
    }

    @IsTest
    static void unSiniestroPagadoNoSeReabre() {
        Account asegurado = TestDataFactory.crearAsegurado();
        Poliza__c poliza = TestDataFactory.construirPolizas(1, asegurado.Id, 'Auto', 100)[0];
        insert poliza;
        Siniestro__c siniestro = TestDataFactory.construirSiniestro(poliza.Id, 500);
        siniestro.Estado__c = SiniestroEstado.PAGADO;
        insert siniestro;

        siniestro.Estado__c = SiniestroEstado.ABIERTO;
        Database.SaveResult resultado = Database.update(siniestro, false);

        Assert.isFalse(resultado.isSuccess());
    }
}
