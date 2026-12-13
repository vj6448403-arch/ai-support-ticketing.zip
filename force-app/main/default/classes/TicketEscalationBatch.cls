// Escalates open tickets that passed their SLA due date.
// Schedule it (see README) to run every hour.
public with sharing class TicketEscalationBatch implements Database.Batchable<SObject>, Schedulable {

    public Database.QueryLocator start(Database.BatchableContext bc) {
        Datetime rightNow = System.now();
        return Database.getQueryLocator([
            SELECT Id FROM Case
            WHERE IsClosed = false AND IsEscalated = false AND SLA_Due_Date__c < :rightNow
        ]);
    }

    public void execute(Database.BatchableContext bc, List<Case> scope) {
        for (Case c : scope) {
            c.IsEscalated = true;
        }
        update scope;
    }

    public void finish(Database.BatchableContext bc) {
        // nothing to do after the batch
    }

    public void execute(SchedulableContext sc) {
        Database.executeBatch(new TicketEscalationBatch(), 200);
    }
}
