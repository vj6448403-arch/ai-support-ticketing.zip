@IsTest
private class TicketTests {

    private static Case makeCase(String type, String priority) {
        Case c = new Case(Subject = 'Test ticket', Origin = 'Web', Status = 'New',
                          Service_Type__c = type, Priority = priority,
                          Description = 'Customer cannot connect');
        insert c;
        return c;
    }

    @IsTest
    static void networkOutageBecomesHighPriority() {
        Case c = makeCase('Network Outage', 'Low');
        c = [SELECT Priority, SLA_Due_Date__c FROM Case WHERE Id = :c.Id];
        System.assertEquals('High', c.Priority);
        System.assertNotEquals(null, c.SLA_Due_Date__c);
    }

    @IsTest
    static void billingKeepsGivenPriority() {
        Case c = makeCase('Billing', 'Low');
        c = [SELECT Priority FROM Case WHERE Id = :c.Id];
        System.assertEquals('Low', c.Priority);
    }

    @IsTest
    static void cannotCloseWithoutResolution() {
        Case c = makeCase('Billing', 'Medium');
        c.Status = 'Closed';
        Database.SaveResult sr = Database.update(c, false);
        System.assertEquals(false, sr.isSuccess());

        c.Resolution_Notes__c = 'Refund issued';
        sr = Database.update(c, false);
        System.assertEquals(true, sr.isSuccess());
    }

    @IsTest
    static void overdueTicketGetsEscalated() {
        Case c = makeCase('Billing', 'Medium');
        c.SLA_Due_Date__c = System.now().addHours(-2);
        update c;

        Test.startTest();
        Database.executeBatch(new TicketEscalationBatch());
        Test.stopTest();

        System.assertEquals(true, [SELECT IsEscalated FROM Case WHERE Id = :c.Id].IsEscalated);
    }

    @IsTest
    static void summaryActionSavesSummary() {
        Case c = makeCase('SIM Activation', 'Medium');
        TicketSummaryAction.Request req = new TicketSummaryAction.Request();
        req.caseId = c.Id;

        List<TicketSummaryAction.Result> out = TicketSummaryAction.summarize(
            new List<TicketSummaryAction.Request>{ req });

        System.assert(out[0].summary.contains('SIM Activation'));
        System.assertNotEquals(null, [SELECT AI_Summary__c FROM Case WHERE Id = :c.Id].AI_Summary__c);
    }
}
