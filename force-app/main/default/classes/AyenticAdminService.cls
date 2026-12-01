/**
 * Pestaña Configuración IA: integraciones y prueba de conexión con GitHub.
 * Ningún secreto se guarda en registros: las credenciales van en Named Credentials.
 */
public with sharing class AyenticAdminService {
    public static final String GITHUB = 'GitHub';
    public static final String OK = 'ok';
    public static final String ERROR = 'error';

    /** Datos NO secretos que se guardan por integración. Cualquier otra clave se descarta. */
    private static final Map<String, Set<String>> CAMPOS = new Map<String, Set<String>>{
        'Jira' => new Set<String>{ 'baseUrl', 'projectKey', 'issueType' },
        'ServiceNow' => new Set<String>{ 'instanceUrl', 'assignmentGroup', 'category' },
        'Slack' => new Set<String>{ 'channel' },
        'Azure DevOps' => new Set<String>{ 'organization', 'project', 'workItemType' }
    };

    /** @return integraciones guardadas */
    public static List<Ayentic_Integration__c> integraciones() {
        return new AyenticIntegrationSelector().selectAllByName().values();
    }

    /**
     * Guarda los datos no secretos de una integración disponible (GitHub no: su repo está en GitHub_Config__mdt).
     * @param tipo nombre de la integración
     * @param configJson objeto JSON con los campos del formulario
     */
    public static void guardarIntegracion(String tipo, String configJson) {
        Set<String> permitidos = CAMPOS.get(tipo);
        if (permitidos == null) {
            throw new IllegalArgumentException('Integración no admitida: ' + tipo);
        }
        Map<String, Object> datos = String.isBlank(configJson)
            ? new Map<String, Object>()
            : (Map<String, Object>) JSON.deserializeUntyped(configJson);
        Map<String, String> limpio = new Map<String, String>();
        for (String campo : permitidos) {
            String valor = datos.get(campo) == null ? null : String.valueOf(datos.get(campo)).trim();
            if (String.isNotBlank(valor)) {
                limpio.put(campo, valor.left(255));
            }
        }
        Ayentic_Integration__c rec = registro(tipo);
        rec.Config_JSON__c = JSON.serialize(limpio);
        upsert as user rec;
    }

    /**
     * Prueba la Named Credential GitHub_API contra el repositorio configurado y guarda el resultado.
     * Callout primero y DML después; el error se devuelve, no se lanza, para no deshacer el registro.
     * @return mensaje y si la conexión es correcta
     */
    public static AyenticAdminController.Prueba probarGitHub() {
        AyenticAdminController.Prueba prueba = new AyenticAdminController.Prueba();
        try {
            prueba.mensaje = 'Conexión correcta con ' + GitHubService.getRepoFullName();
            prueba.ok = true;
        } catch (Exception e) {
            prueba.mensaje = e.getMessage().abbreviate(255);
            prueba.ok = false;
        }
        Ayentic_Integration__c rec = registro(GITHUB);
        rec.Last_Test_Status__c = prueba.ok ? OK : ERROR;
        rec.Last_Test_Date__c = Datetime.now();
        upsert as user rec;
        return prueba;
    }

    private static Ayentic_Integration__c registro(String tipo) {
        Ayentic_Integration__c rec = new AyenticIntegrationSelector().selectAllByName().get(tipo);
        return rec != null ? rec : new Ayentic_Integration__c(Name = tipo);
    }
}
