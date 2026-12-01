/**
 * Único punto de acceso SOQL a Ayentic_Integration__c.
 */
public inherited sharing class AyenticIntegrationSelector {
    /**
     * Todas las integraciones guardadas.
     * @return integración por nombre (GitHub, Jira, ServiceNow, Slack, Azure DevOps)
     */
    public Map<String, Ayentic_Integration__c> selectAllByName() {
        Map<String, Ayentic_Integration__c> porNombre = new Map<String, Ayentic_Integration__c>();
        for (Ayentic_Integration__c i : [
            SELECT Id, Name, Config_JSON__c, Last_Test_Status__c, Last_Test_Date__c
            FROM Ayentic_Integration__c
            WITH USER_MODE
        ]) {
            porNombre.put(i.Name, i);
        }
        return porNombre;
    }
}
