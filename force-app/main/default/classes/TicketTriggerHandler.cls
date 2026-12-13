public with sharing class TicketTriggerHandler {

    public static void beforeInsert(List<Case> newCases) {
        for (Case c : newCases) {
            TicketSLAService.applyPriority(c);
            TicketSLAService.setSlaDueDate(c);
        }
    }

    public static void beforeUpdate(List<Case> newCases, Map<Id, Case> oldMap) {
        for (Case c : newCases) {
            Case oldCase = oldMap.get(c.Id);
            Boolean changed = c.Priority != oldCase.Priority
                           || c.Service_Type__c != oldCase.Service_Type__c;
            if (changed) {
                TicketSLAService.applyPriority(c);
                TicketSLAService.setSlaDueDate(c);
            }
        }
    }
}
