public with sharing class SalesDashboardController {
    private static Decimal amount(AggregateResult row, String field) {
        return row.get(field) == null ? 0 : (Decimal)row.get(field);
    }

    private static Decimal percent(Decimal part, Decimal total) {
        return total == 0 ? null : (100 * part / total).setScale(1);
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Decimal> overview() {
        Decimal leads = 0, hot = 0, converted = 0;
        Decimal active = 0, pipeline = 0, expected = 0, won = 0, wins = 0, closed = 0;
        Decimal goal = 0, actual = 0;
        for (AggregateResult row : [
            SELECT IsConverted, Qualification_Level__c, COUNT(Id) qty
            FROM Lead WITH USER_MODE GROUP BY IsConverted, Qualification_Level__c
        ]) {
            Integer qty = (Integer)row.get('qty');
            leads += qty;
            if ((Boolean)row.get('IsConverted')) converted += qty;
            else if (row.get('Qualification_Level__c') == 'Hot') hot += qty;
        }
        for (AggregateResult row : [
            SELECT IsClosed, IsWon, SUM(Amount) volume, SUM(ExpectedRevenue) weighted, COUNT(Id) qty
            FROM Opportunity WITH USER_MODE GROUP BY IsClosed, IsWon
        ]) {
            Integer qty = (Integer)row.get('qty');
            if (!(Boolean)row.get('IsClosed')) {
                active += qty;
                pipeline += amount(row, 'volume');
                expected += amount(row, 'weighted');
            } else {
                closed += qty;
                if ((Boolean)row.get('IsWon')) {
                    wins += qty;
                    won += amount(row, 'volume');
                }
            }
        }
        for (Sales_Target__c target : SalesTargetService.current()) {
            goal += target.Target_Amount__c;
            actual += target.Won_Revenue__c;
        }
        return new Map<String,Decimal>{
            'leads' => leads, 'hot' => hot, 'active' => active, 'pipeline' => pipeline,
            'expected' => expected, 'won' => won, 'conversion' => percent(converted, leads),
            'win' => percent(wins, closed), 'achievement' => percent(actual, goal)
        };
    }

    @AuraEnabled(cacheable=true)
    public static List<Opportunity> pipeline(Id afterId) {
        if (afterId == null) {
            return [SELECT Id, Name, StageName, Amount, Probability, CloseDate, Risk_Level__c, OwnerId, Account.Name
                    FROM Opportunity WITH USER_MODE ORDER BY Id LIMIT 200];
        }
        return [SELECT Id, Name, StageName, Amount, Probability, CloseDate, Risk_Level__c, OwnerId, Account.Name
                FROM Opportunity WHERE Id > :afterId WITH USER_MODE ORDER BY Id LIMIT 200];
    }

    @AuraEnabled(cacheable=true)
    public static List<OpportunityLineItem> products(Id recordId) {
        return [SELECT Id, Product2.Name, Quantity, TotalPrice FROM OpportunityLineItem
                WHERE OpportunityId = :recordId WITH USER_MODE ORDER BY CreatedDate DESC LIMIT 100];
    }
}
