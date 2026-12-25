public with sharing class SalesInteractionController {
    @AuraEnabled(cacheable=true)
    public static Map<String, List<SObject>> timeline(Id recordId) {
        Map<String,List<SObject>> result = new Map<String,List<SObject>>();
        if (recordId == null) return result;
        Schema.SObjectType kind = recordId.getSObjectType();
        Boolean person = kind == Lead.SObjectType || kind == Contact.SObjectType;
        if (!person && kind != Account.SObjectType && kind != Opportunity.SObjectType) return result;
        if (person) {
            result.put('tasks', [SELECT Id, Subject, ActivityDate, Status, IsClosed, TaskSubtype
                FROM Task WHERE WhoId = :recordId WITH USER_MODE ORDER BY ActivityDate DESC NULLS LAST LIMIT 50]);
            result.put('events', [SELECT Id, Subject, StartDateTime FROM Event WHERE WhoId = :recordId
                WITH USER_MODE ORDER BY StartDateTime DESC LIMIT 50]);
        } else {
            result.put('tasks', [SELECT Id, Subject, ActivityDate, Status, IsClosed, TaskSubtype
                FROM Task WHERE WhatId = :recordId WITH USER_MODE ORDER BY ActivityDate DESC NULLS LAST LIMIT 50]);
            result.put('events', [SELECT Id, Subject, StartDateTime FROM Event WHERE WhatId = :recordId
                WITH USER_MODE ORDER BY StartDateTime DESC LIMIT 50]);
        }
        if (kind != Lead.SObjectType) {
            Id accountId = kind == Account.SObjectType ? recordId : null;
            Id contactId = kind == Contact.SObjectType ? recordId : null;
            Id dealId = kind == Opportunity.SObjectType ? recordId : null;
            result.put('interactions', [
                SELECT Id, Interaction_Type__c, Interaction_Date__c, Outcome__c, Next_Action__c
                FROM Sales_Interaction__c
                WHERE (Account__c != null AND Account__c = :accountId)
                   OR (Contact__c != null AND Contact__c = :contactId)
                   OR (Opportunity__c != null AND Opportunity__c = :dealId)
                WITH USER_MODE ORDER BY Interaction_Date__c DESC LIMIT 50
            ]);
        }
        return result;
    }
}
