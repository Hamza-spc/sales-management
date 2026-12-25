public with sharing class TargetSnapshot implements Database.Batchable<Sales_Target__c> {
    public Database.QueryLocator start(Database.BatchableContext context) {
        return Database.getQueryLocator([
            SELECT Id, Sales_Representative__c, Period_Start__c, Period_End__c
            FROM Sales_Target__c WHERE Status__c != 'Planned' WITH USER_MODE
        ]);
    }

    public void execute(Database.BatchableContext context, List<Sales_Target__c> scope) {
        SalesTargetService.calculate(scope);
        List<Sales_Target__c> changes = new List<Sales_Target__c>();
        for (Sales_Target__c row : scope) {
            changes.add(new Sales_Target__c(Id = row.Id, Won_Revenue__c = row.Won_Revenue__c,
                Snapshot_Date__c = row.Snapshot_Date__c));
        }
        update as user changes;
    }

    public void finish(Database.BatchableContext context) {}
}
