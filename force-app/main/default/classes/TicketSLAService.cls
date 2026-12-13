public with sharing class TicketSLAService {

    // Hours allowed to resolve a ticket, by priority
    private static final Map<String, Integer> SLA_HOURS = new Map<String, Integer>{
        'High' => 4,
        'Medium' => 24,
        'Low' => 72
    };

    // Network outages are always urgent. Anything without a priority becomes Medium.
    public static void applyPriority(Case c) {
        if (c.Service_Type__c == 'Network Outage') {
            c.Priority = 'High';
        } else if (c.Priority == null) {
            c.Priority = 'Medium';
        }
    }

    // SLA deadline = ticket created time + hours for its priority
    public static void setSlaDueDate(Case c) {
        Integer hours = SLA_HOURS.containsKey(c.Priority) ? SLA_HOURS.get(c.Priority) : 24;
        Datetime startTime = c.CreatedDate != null ? c.CreatedDate : System.now();
        c.SLA_Due_Date__c = startTime.addHours(hours);
    }
}
