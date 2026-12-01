/**
 * Valores de Siniestro__c.Estado__c. Ningún otro sitio escribe estos literales.
 */
public inherited sharing class SiniestroEstado {
    public static final String ABIERTO = 'Abierto';
    public static final String EN_PERITACION = 'En_peritacion';
    public static final String ACEPTADO = 'Aceptado';
    public static final String RECHAZADO = 'Rechazado';
    public static final String PAGADO = 'Pagado';
    public static final String CERRADO = 'Cerrado';

    /** Siniestros todavía en tramitación. */
    public static final Set<String> ABIERTOS = new Set<String>{ ABIERTO, EN_PERITACION, ACEPTADO };
    /** Estados finales: no se reabren. */
    public static final Set<String> FINALES = new Set<String>{ RECHAZADO, PAGADO, CERRADO };
}
