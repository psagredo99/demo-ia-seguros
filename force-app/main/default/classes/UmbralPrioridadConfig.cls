/**
 * Único punto de lectura de UmbralPrioridad__mdt.
 */
public inherited sharing class UmbralPrioridadConfig {
    private static Map<String, UmbralPrioridad__mdt> umbrales;

    /**
     * Prioridad de un siniestro según su importe reclamado.
     * @param importe importe reclamado en euros
     * @return Alta, Media o Baja
     */
    public static String prioridadPara(Decimal importe) {
        if (umbrales == null) {
            umbrales = UmbralPrioridad__mdt.getAll();
        }
        Decimal valor = importe == null ? 0 : importe;
        for (String prioridad : new List<String>{ 'Alta', 'Media' }) {
            UmbralPrioridad__mdt umbral = umbrales.get(prioridad);
            if (umbral != null && valor >= umbral.ImporteMinimo__c) {
                return prioridad;
            }
        }
        return 'Baja';
    }
}
