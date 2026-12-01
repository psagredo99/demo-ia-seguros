/**
 * Controlador del LWC ayenticAdminPanel (pestaña Configuración IA). Solo delega.
 * El acceso lo da el permission set Ayentic_Admin.
 */
public with sharing class AyenticAdminController {
    /** Parámetros del pipeline + repositorio (solo lectura, GitHub_Config__mdt). */
    public class Config {
        @AuraEnabled
        public Integer umbral { get; set; }
        @AuraEnabled
        public String modelo { get; set; }
        @AuraEnabled
        public Boolean autoEscalado { get; set; }
        @AuraEnabled
        public String repositorio { get; set; }
        @AuraEnabled
        public String label { get; set; }
    }

    /** Resultado de una prueba de conexión. */
    public class Prueba {
        @AuraEnabled
        public Boolean ok { get; set; }
        @AuraEnabled
        public String mensaje { get; set; }
    }

    /** @return configuración efectiva del pipeline */
    @AuraEnabled(cacheable=true)
    public static Config getConfig() {
        Config c = new Config();
        c.umbral = AyenticConfig.umbralAsistido();
        c.modelo = AyenticConfig.modeloDesarrollo();
        c.autoEscalado = AyenticConfig.autoEscalado();
        c.repositorio = GitHubConfig.propietario() + '/' + GitHubConfig.repositorio();
        c.label = GitHubConfig.label();
        return c;
    }

    /**
     * Guarda los parámetros del pipeline.
     * @param umbral score 1-5 a partir del cual se usa el modo asistido
     * @param modelo modelo de diseño y desarrollo
     * @param autoEscalado false = todo bug o mejora a modo asistido
     */
    @AuraEnabled
    public static void saveConfig(Integer umbral, String modelo, Boolean autoEscalado) {
        try {
            AyenticConfig.guardar(umbral, modelo, autoEscalado);
        } catch (Exception e) {
            throw new AuraHandledException('No se pudo guardar la configuración: ' + e.getMessage());
        }
    }

    /** @return integraciones guardadas (datos no secretos y última prueba) */
    @AuraEnabled(cacheable=true)
    public static List<Ayentic_Integration__c> getIntegrations() {
        return AyenticAdminService.integraciones();
    }

    /**
     * Guarda los datos no secretos de una integración.
     * @param tipo nombre de la integración
     * @param configJson campos del formulario en JSON
     */
    @AuraEnabled
    public static void saveIntegration(String tipo, String configJson) {
        try {
            AyenticAdminService.guardarIntegracion(tipo, configJson);
        } catch (Exception e) {
            throw new AuraHandledException('No se pudo guardar la integración: ' + e.getMessage());
        }
    }

    /** @return resultado de probar GitHub_API contra el repositorio configurado */
    @AuraEnabled
    public static Prueba testGitHubConnection() {
        return AyenticAdminService.probarGitHub();
    }

    /** @return número de tickets por estado */
    @AuraEnabled(cacheable=true)
    public static Map<String, Integer> getTicketCounts() {
        return new DevRequestSelector().countByStatus();
    }
}
