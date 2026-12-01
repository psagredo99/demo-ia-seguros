/**
 * Datos de prueba comunes.
 */
@IsTest
public class TestDataFactory {
    /** Contador para que ClaveMiembro__c sea única entre llamadas de un mismo test. */
    private static Integer secuenciaAcciones = 0;

    /**
     * Asegurado de prueba.
     * @return cuenta insertada
     */
    public static Account crearAsegurado() {
        Account asegurado = new Account(Name = 'Asegurado Test');
        insert asegurado;
        return asegurado;
    }

    /**
     * Pólizas sin insertar, en vigor, con un año de vigencia que termina dentro de diasHastaVencimiento.
     * @param numero cuántas
     * @param aseguradoId cuenta
     * @param ramo valor de Ramo__c
     * @param diasHastaVencimiento días desde hoy hasta el vencimiento
     * @return pólizas sin insertar
     */
    public static List<Poliza__c> construirPolizas(Integer numero, Id aseguradoId, String ramo, Integer diasHastaVencimiento) {
        List<Poliza__c> polizas = new List<Poliza__c>();
        Date vencimiento = Date.today().addDays(diasHastaVencimiento);
        for (Integer i = 0; i < numero; i++) {
            polizas.add(new Poliza__c(
                Asegurado__c = aseguradoId,
                Ramo__c = ramo,
                Estado__c = PolizaEstado.EN_VIGOR,
                FechaEfecto__c = vencimiento.addYears(-1),
                FechaVencimiento__c = vencimiento,
                PrimaAnual__c = 500
            ));
        }
        return polizas;
    }

    /**
     * Siniestro sin insertar, ocurrido ayer.
     * @param polizaId póliza
     * @param importe importe reclamado
     * @return siniestro sin insertar
     */
    public static Siniestro__c construirSiniestro(Id polizaId, Decimal importe) {
        return new Siniestro__c(
            Poliza__c = polizaId,
            Tipo__c = 'Robo',
            FechaOcurrencia__c = Date.today().addDays(-1),
            ImporteReclamado__c = importe
        );
    }

    /**
     * Acciones comerciales sin insertar, con ClaveMiembro__c única por registro.
     * @param numero cuántas
     * @param aseguradoId cuenta
     * @param polizaId póliza (puede ser null)
     * @param tipologia valor de Tipologia__c
     * @param estado valor de Estado__c (usar AccionComercialEstado)
     * @param finVigencia fecha de fin de vigencia (puede ser null)
     * @return acciones sin insertar
     */
    public static List<Accion_Comercial__c> construirAcciones(Integer numero, Id aseguradoId, Id polizaId, String tipologia, String estado, Date finVigencia) {
        List<Accion_Comercial__c> acciones = new List<Accion_Comercial__c>();
        for (Integer i = 0; i < numero; i++) {
            secuenciaAcciones++;
            acciones.add(new Accion_Comercial__c(
                Asegurado__c = aseguradoId,
                Poliza__c = polizaId,
                Tipologia__c = tipologia,
                Estado__c = estado,
                FinVigencia__c = finVigencia,
                ClaveMiembro__c = tipologia + '-TEST-' + secuenciaAcciones
            ));
        }
        return acciones;
    }
}
