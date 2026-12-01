/**
 * Valores de Accion_Comercial__c.Estado__c. Ningún otro sitio escribe estos literales.
 */
public inherited sharing class AccionComercialEstado {
    public static final String OFERTADO = 'Ofertado';
    public static final String CONTACTADO = 'Contactado';
    public static final String NO_CONTACTADO = 'No_contactado';
    public static final String CADUCADO = 'Caducado';
    public static final String NO_APLICA = 'No_aplica';

    /** Acciones pendientes de gestión. */
    public static final Set<String> ABIERTAS = new Set<String>{ OFERTADO, NO_CONTACTADO };
    /** Acciones ya gestionadas o descartadas. */
    public static final Set<String> CERRADAS = new Set<String>{ CONTACTADO, CADUCADO, NO_APLICA };
}
