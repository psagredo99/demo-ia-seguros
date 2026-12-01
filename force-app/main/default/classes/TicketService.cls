/**
 * Tickets del panel: issue de GitHub estructurado (lo procesa el pipeline Ayentic) + Dev_Request__c.
 * Callouts SIEMPRE antes del DML: Salesforce no permite un callout después de un DML.
 */
public with sharing class TicketService {
    private static final String LABEL_RESPUESTA = 'respuesta-propuesta';
    private static final String NL = '\n';

    /**
     * Abre el issue, guarda el ticket y adjunta el archivo si lo hay.
     * @param t datos del formulario
     * @return el ticket creado (con su número DR-xxxx)
     */
    public static Dev_Request__c crear(TicketController.TicketInput t) {
        resolverNombres(t.affectedRecords);
        String cuerpo = cuerpoIssue(t);
        GitHubService.IssueResult issue = GitHubService.createIssue(
            '[' + t.ticketType + '] ' + t.title,
            cuerpo,
            new List<String>{ GitHubConfig.label() }
        );

        Dev_Request__c ticket = new Dev_Request__c(
            Summary__c = t.title,
            Description__c = cuerpo,
            Type__c = t.ticketType,
            Affected_Record__c = resumenAfectados(t.affectedRecords),
            Source__c = 'Salesforce Panel',
            Status__c = TicketEstado.RECIBIDO,
            GitHub_Issue_Number__c = issue.issueNumber,
            GitHub_URL__c = issue.url
        );
        insert as user ticket;

        if (String.isNotBlank(t.fileBase64) && String.isNotBlank(t.fileName)) {
            insert as user new ContentVersion(
                Title = t.fileName,
                PathOnClient = t.fileName,
                VersionData = EncodingUtil.base64Decode(t.fileBase64),
                FirstPublishLocationId = ticket.Id
            );
        }
        return new DevRequestSelector().selectById(ticket.Id);
    }

    /**
     * Comenta la resolución en el issue, lo cierra y marca el ticket como resuelto.
     * @param ticketId Id del ticket
     * @param tipo tipo de resolución
     * @param nota nota opcional
     */
    public static void cerrar(Id ticketId, String tipo, String nota) {
        Dev_Request__c ticket = new DevRequestSelector().selectById(ticketId);
        if (ticket.GitHub_Issue_Number__c != null) {
            Integer issue = ticket.GitHub_Issue_Number__c.intValue();
            String comentario = '**Resolución:** ' + (String.isNotBlank(tipo) ? tipo : 'Sin especificar');
            if (String.isNotBlank(nota)) {
                comentario += NL + NL + nota;
            }
            comentario += NL + NL + '_Cerrado desde el panel de Salesforce._';
            GitHubService.commentIssue(issue, comentario);
            GitHubService.closeIssue(issue);
        }
        ticket.Status__c = TicketEstado.RESUELTO;
        ticket.Resolution_Type__c = tipo;
        ticket.Resolution__c = nota;
        update as user ticket;
    }

    /**
     * La respuesta propuesta no resuelve el caso: lo avisa en el issue y devuelve el ticket a revisión.
     * @param ticketId Id del ticket
     */
    public static void rechazarRespuesta(Id ticketId) {
        Dev_Request__c ticket = new DevRequestSelector().selectById(ticketId);
        if (ticket.GitHub_Issue_Number__c != null) {
            Integer issue = ticket.GitHub_Issue_Number__c.intValue();
            GitHubService.commentIssue(
                issue,
                '⚠️ El usuario indica que la respuesta propuesta **no resuelve su caso**. Vuelve al equipo para revisarlo.'
            );
            GitHubService.removeLabel(issue, LABEL_RESPUESTA);
        }
        ticket.Status__c = TicketEstado.EN_REVISION;
        ticket.Resolution__c = null;
        ticket.Resolution_Type__c = null;
        update as user ticket;
    }

    /** Cuerpo Markdown estructurado que el agente de intake analiza. */
    private static String cuerpoIssue(TicketController.TicketInput t) {
        String b;
        if (t.ticketType == 'Incidencia') {
            b = '## 🐞 Incidencia' + NL + NL;
            b += '**Resumen:** ' + t.title + NL + NL;
            b += '### Descripción' + NL + oGuion(t.description) + NL + NL;
            b += '### Pasos para reproducir' + NL + oGuion(t.stepsToReproduce) + NL + NL;
            b += '### Resultado esperado' + NL + oGuion(t.expectedResult) + NL + NL;
            b += '### Registros afectados' + NL + listaAfectados(t.affectedRecords) + NL + NL;
            b +=
                '### Adjuntos' + NL +
                (String.isNotBlank(t.fileName)
                    ? 'Archivo `' + t.fileName + '` adjunto al ticket de Salesforce.'
                    : 'Ninguno') +
                NL + NL;
        } else {
            b = '## ✨ Propuesta de mejora' + NL + NL;
            b += '**Resumen:** ' + t.title + NL + NL;
            b += '### Descripción / objetivo' + NL + oGuion(t.description) + NL + NL;
            b += '### Criterios de aceptación' + NL + oGuion(t.acceptanceCriteria) + NL + NL;
        }
        b += '### Reportado por' + NL + UserInfo.getName() + ' (`' + UserInfo.getUserName() + '`)' + NL + NL;
        b += '---' + NL;
        b +=
            '<!-- ayentic:meta type=' + t.ticketType +
            ' source=salesforce-panel reporter=' + UserInfo.getUserName() + ' -->' + NL;
        b += '_Creado desde el panel de tickets de Salesforce._';
        return b;
    }

    private static String oGuion(String valor) {
        return String.isBlank(valor) ? '_(sin especificar)_' : valor;
    }

    /** Nombre real de cada registro afectado, resuelto en servidor a partir de su Id. */
    private static void resolverNombres(List<TicketController.AffectedRecord> recs) {
        if (recs == null || recs.isEmpty()) {
            return;
        }
        Set<Id> ids = new Set<Id>();
        for (TicketController.AffectedRecord r : recs) {
            ids.add((Id) r.recordId);
        }
        Map<Id, String> nombres = new DevRequestSelector().selectNombres(ids);
        for (TicketController.AffectedRecord r : recs) {
            Id recId = (Id) r.recordId;
            r.objectApiName = String.valueOf(recId.getSObjectType());
            r.label = nombres.containsKey(recId) ? nombres.get(recId) : r.recordId;
        }
    }

    private static String listaAfectados(List<TicketController.AffectedRecord> recs) {
        if (recs == null || recs.isEmpty()) {
            return '_(ninguno)_';
        }
        String base = URL.getOrgDomainUrl().toExternalForm();
        List<String> lineas = new List<String>();
        for (TicketController.AffectedRecord r : recs) {
            String enlace = base + '/lightning/r/' + r.objectApiName + '/' + r.recordId + '/view';
            lineas.add('- **' + r.objectApiName + '** — [' + r.label + '](' + enlace + ') `' + r.recordId + '`');
        }
        return String.join(lineas, NL);
    }

    private static String resumenAfectados(List<TicketController.AffectedRecord> recs) {
        if (recs == null || recs.isEmpty()) {
            return null;
        }
        List<String> partes = new List<String>();
        for (TicketController.AffectedRecord r : recs) {
            partes.add(r.objectApiName + ': ' + r.label);
        }
        return String.join(partes, '; ').abbreviate(255);
    }
}
