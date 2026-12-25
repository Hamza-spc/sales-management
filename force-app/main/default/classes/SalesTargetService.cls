public with sharing class SalesTargetService {
    @AuraEnabled(cacheable=true)
    public static List<Sales_Target__c> current() {
        Date today = Date.today();
        List<Sales_Target__c> targets = [
            SELECT Id, Sales_Representative__c, Sales_Representative__r.Name, Target_Amount__c,
                   Period_Start__c, Period_End__c
            FROM Sales_Target__c WHERE Status__c = 'Active'
            AND Period_Start__c <= :today AND Period_End__c >= :today
            WITH USER_MODE ORDER BY Period_Start__c DESC, Id
        ];
        calculate(targets);
        return targets;
    }

    // Each period includes both endpoints. Ownership, not account ownership, credits a win.
    public static void calculate(List<Sales_Target__c> targets) {
        if (targets.isEmpty()) return;
        Date first = targets[0].Period_Start__c;
        Date last = targets[0].Period_End__c;
        Map<Id,List<Sales_Target__c>> byRep = new Map<Id,List<Sales_Target__c>>();
        for (Sales_Target__c target : targets) {
            Id rep = target.Sales_Representative__c;
            if (!byRep.containsKey(rep)) byRep.put(rep, new List<Sales_Target__c>());
            byRep.get(rep).add(target);
            if (target.Period_Start__c < first) first = target.Period_Start__c;
            if (target.Period_End__c > last) last = target.Period_End__c;
            target.Won_Revenue__c = 0;
            target.Snapshot_Date__c = Date.today();
        }
        Set<Id> owners = byRep.keySet();
        for (Opportunity deal : [
            SELECT OwnerId, Amount, CloseDate FROM Opportunity
            WHERE OwnerId IN :owners AND IsWon = true AND Amount != null
            AND CloseDate >= :first AND CloseDate <= :last WITH USER_MODE
        ]) {
            for (Sales_Target__c target : byRep.get(deal.OwnerId)) {
                if (deal.CloseDate >= target.Period_Start__c && deal.CloseDate <= target.Period_End__c) {
                    target.Won_Revenue__c += deal.Amount;
                }
            }
        }
    }
}
