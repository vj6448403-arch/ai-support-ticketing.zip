// Apex action the Agentforce agent calls to summarize a ticket.
public with sharing class TicketSummaryAction {

    public class Request {
        @InvocableVariable(label='Case Id' required=true)
        public Id caseId;
    }

    public class Result {
        @InvocableVariable(label='Summary')
        public String summary;
    }

    @InvocableMethod(label='Summarize Support Ticket' description='Builds a short summary of a case and saves it on the case')
    public static List<Result> summarize(List<Request> requests) {
        Set<Id> ids = new Set<Id>();
        for (Request r : requests) {
            ids.add(r.caseId);
        }

        Map<Id, Case> cases = new Map<Id, Case>([
            SELECT Id, CaseNumber, Subject, Status, Priority, Service_Type__c,
                   SLA_Due_Date__c, Description,
                   (SELECT CommentBody FROM CaseComments ORDER BY CreatedDate DESC LIMIT 3)
            FROM Case WHERE Id IN :ids
        ]);

        List<Result> results = new List<Result>();
        List<Case> toUpdate = new List<Case>();

        for (Request r : requests) {
            Result res = new Result();
            Case c = cases.get(r.caseId);
            if (c == null) {
                res.summary = 'Case not found.';
            } else {
                res.summary = buildSummary(c);
                toUpdate.add(new Case(Id = c.Id, AI_Summary__c = res.summary));
            }
            results.add(res);
        }

        if (!toUpdate.isEmpty()) {
            update toUpdate;
        }
        return results;
    }

    private static String buildSummary(Case c) {
        String text = 'Ticket ' + c.CaseNumber + ': ' + c.Subject + '\n';
        text += 'Type: ' + c.Service_Type__c + ' | Priority: ' + c.Priority + ' | Status: ' + c.Status + '\n';
        if (c.SLA_Due_Date__c != null) {
            text += 'SLA due: ' + c.SLA_Due_Date__c.format() + '\n';
        }
        if (!String.isBlank(c.Description)) {
            text += 'Issue: ' + c.Description.abbreviate(300) + '\n';
        }
        for (CaseComment cc : c.CaseComments) {
            text += 'Note: ' + cc.CommentBody.abbreviate(150) + '\n';
        }
        return text;
    }
}
