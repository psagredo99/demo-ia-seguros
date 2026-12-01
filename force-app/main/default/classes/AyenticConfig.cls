/**
 * Único punto de lectura y escritura de Ayentic_Config__c (Custom Setting jerárquica, registro de la organización).
 * El workflow ayentic-intake lee los mismos campos con `sf data query` y aplica estos mismos valores por defecto.
 */
public with sharing class AyenticConfig {
    public static final Integer UMBRAL_POR_DEFECTO = 4;
    public static final String MODELO_POR_DEFECTO = 'claude-opus-5-5';
    public static final Set<String> MODELOS = new Set<String>{ 'claude-opus-5-5', 'claude-sonnet-5-5' };

    private static Ayentic_Config__c org() {
        return Ayentic_Config__c.getOrgDefaults();
    }

    /** @return score (1-5) a partir del cual un bug o mejora va a modo asistido */
    public static Integer umbralAsistido() {
        Decimal valor = org().Scoring_Threshold__c;
        return valor == null ? UMBRAL_POR_DEFECTO : valor.intValue();
    }

    /** @return modelo de diseño y desarrollo del pipeline autónomo */
    public static String modeloDesarrollo() {
        String valor = org().Default_Model__c;
        return MODELOS.contains(valor) ? valor : MODELO_POR_DEFECTO;
    }

    /** @return false si ningún bug ni mejora debe lanzar el pipeline autónomo (sin registro: true) */
    public static Boolean autoEscalado() {
        Ayentic_Config__c s = org();
        return s.Id == null || s.Auto_Escalate__c;
    }

    /**
     * Guarda los parámetros en el registro de la organización.
     * @param umbral score 1-5
     * @param modelo uno de MODELOS
     * @param autoEscalado false = todo a modo asistido
     */
    public static void guardar(Integer umbral, String modelo, Boolean autoEscalado) {
        if (umbral == null || umbral < 1 || umbral > 5) {
            throw new IllegalArgumentException('El umbral debe estar entre 1 y 5.');
        }
        if (!MODELOS.contains(modelo)) {
            throw new IllegalArgumentException('Modelo no admitido: ' + modelo);
        }
        Ayentic_Config__c s = org();
        if (s.Id == null) {
            s = new Ayentic_Config__c(SetupOwnerId = UserInfo.getOrganizationId());
        }
        s.Scoring_Threshold__c = umbral;
        s.Default_Model__c = modelo;
        s.Auto_Escalate__c = autoEscalado == true;
        upsert as user s;
    }
}
