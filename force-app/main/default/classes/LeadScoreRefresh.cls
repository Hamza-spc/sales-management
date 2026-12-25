public with sharing class LeadScoreRefresh implements Schedulable, Database.Batchable<Lead> {
    public void execute(SchedulableContext context) {
        Database.executeBatch(new LeadScoreRefresh(), 100);
        Database.executeBatch(new TargetSnapshot(), 25);
    }

    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([
            SELECT Id, Email, Phone, Company, Estimated_Budget__c, Purchase_Timeframe__c,
                   Decision_Maker__c, Last_Contact_Date__c, Lead_Score__c, Qualification_Level__c
            FROM Lead WHERE IsConverted = false WITH USER_MODE
        ]);
    }

    public void execute(Database.BatchableContext context, List<Lead> scope) {
        List<Lead> changed = new List<Lead>();
        for (Lead row : scope) {
            LeadScoringService.Result result = LeadScoringService.evaluate(row);
            if (row.Lead_Score__c != result.score || row.Qualification_Level__c != result.level) {
                // Sparse update invokes the before trigger against current values.
                changed.add(new Lead(Id = row.Id));
            }
        }
        if (!changed.isEmpty()) update as user changed;
    }

    public void finish(Database.BatchableContext context) {}
}
