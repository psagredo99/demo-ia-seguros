/**
 * Controlador del LWC ticketPanel. Solo delega en TicketService y DevRequestSelector.
 */
public with sharing class TicketController {
    /** Registro afectado que cita quien abre el ticket. */
    public class AffectedRecord {
        @AuraEnabled
        public String objectApiName { get; set; }
        @AuraEnabled
        public String objectLabel { get; set; }
        @AuraEnabled
        public String recordId { get; set; }
        @AuraEnabled
        public String label { get; set; }
    }

    /** Datos del formulario del panel. */
    public class TicketInput {
        @AuraEnabled
        public String title { get; set; }
        @AuraEnabled
        public String description { get; set; }
        @AuraEnabled
        public String ticketType { get; set; }
        @AuraEnabled
        public List<AffectedRecord> affectedRecords { get; set; }
        @AuraEnabled
        public String stepsToReproduce { get; set; }
        @AuraEnabled
        public String expectedResult { get; set; }
        @AuraEnabled
        public String acceptanceCriteria { get; set; }
        @AuraEnabled
        public String fileName { get; set; }
        @AuraEnabled
        public String fileBase64 { get; set; }
    }

    /**
     * Crea el ticket y su issue de GitHub.
     * @param input datos del formulario
     * @return el ticket creado
     */
    @AuraEnabled
    public static Dev_Request__c createTicket(TicketInput input) {
        if (input == null || String.isBlank(input.title)) {
            throw new AuraHandledException('El título es obligatorio.');
        }
        try {
            return TicketService.crear(input);
        } catch (Exception e) {
            throw new AuraHandledException('No se pudo crear el ticket: ' + e.getMessage());
        }
    }

    /**
     * Cierra el ticket y su issue de GitHub.
     * @param ticketId Id del ticket
     * @param resolutionType tipo de resolución
     * @param resolutionNote nota opcional
     */
    @AuraEnabled
    public static void closeTicket(Id ticketId, String resolutionType, String resolutionNote) {
        try {
            TicketService.cerrar(ticketId, resolutionType, resolutionNote);
        } catch (Exception e) {
            throw new AuraHandledException('No se pudo cerrar el ticket: ' + e.getMessage());
        }
    }

    /**
     * El usuario indica que la respuesta propuesta no resuelve su caso.
     * @param ticketId Id del ticket
     */
    @AuraEnabled
    public static void rejectProposedAnswer(Id ticketId) {
        try {
            TicketService.rechazarRespuesta(ticketId);
        } catch (Exception e) {
            throw new AuraHandledException('No se pudo reabrir el ticket: ' + e.getMessage());
        }
    }

    /** @return tickets del usuario actual, los más recientes primero */
    @AuraEnabled(cacheable=true)
    public static List<Dev_Request__c> getMyTickets() {
        return new DevRequestSelector().selectMine();
    }
}
