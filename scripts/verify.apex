// Read-only smoke checks for a freshly seeded Developer Edition lab.
System.assertEquals('Developer Edition', [SELECT OrganizationType FROM Organization LIMIT 1].OrganizationType);
String prefix = 'CI-LAB-V1-%';
System.assertEquals(20,[SELECT COUNT() FROM Account WHERE Demo_Key__c LIKE :prefix]);
System.assertEquals(35,[SELECT COUNT() FROM Contact WHERE Demo_Key__c LIKE :prefix]);
System.assertEquals(10,[SELECT COUNT() FROM Product2 WHERE Demo_Key__c LIKE :prefix AND IsActive=true]);
System.assertEquals(20,[SELECT COUNT() FROM Sales_Interaction__c WHERE Demo_Key__c LIKE :prefix]);
System.assertEquals(40,[SELECT COUNT() FROM Task WHERE Subject LIKE :prefix]);
System.assertEquals(20,[SELECT COUNT() FROM Event WHERE Subject LIKE :prefix]);
System.assert([SELECT COUNT() FROM Sales_Target__c WHERE Demo_Key__c LIKE :prefix]>=4);
Set<Id> hot = new Set<Id>();
Map<String,Integer> levels = new Map<String,Integer>{'Cold'=>0,'Warm'=>0,'Hot'=>0};
for (Lead prospect : [SELECT Id, Qualification_Level__c FROM Lead WHERE Demo_Key__c LIKE :prefix]) {
    String level = prospect.Qualification_Level__c;
    levels.put(level, levels.get(level)+1);
    if (level=='Hot') hot.add(prospect.Id);
}
System.assertEquals(17,levels.get('Cold'));
System.assertEquals(17,levels.get('Warm'));
System.assertEquals(16,levels.get('Hot'));
Set<Id> assigned = new Set<Id>();
for (Task followUp : [SELECT WhoId, Priority FROM Task WHERE WhoId IN :hot AND IsClosed=false
        AND Subject='CRM | Contact hot lead']) {
    System.assertEquals('High',followUp.Priority);
    System.assert(assigned.add(followUp.WhoId),'Duplicate Hot lead call');
}
System.assertEquals(hot,assigned);
List<Opportunity> deals = [SELECT Id, StageName, Amount, Risk_Level__c, Last_Stage_Change__c,
    (SELECT Id FROM OpportunityLineItems) FROM Opportunity WHERE Demo_Key__c LIKE :prefix];
System.assertEquals(40,deals.size());
Set<String> stages = new Set<String>();
for (Opportunity deal : deals) {
    stages.add(deal.StageName);
    System.assertEquals(1,deal.OpportunityLineItems.size());
    System.assert(deal.Amount>0);
    System.assertNotEquals(null,deal.Risk_Level__c);
    System.assertNotEquals(null,deal.Last_Stage_Change__c);
}
System.assertEquals(7,stages.size());
