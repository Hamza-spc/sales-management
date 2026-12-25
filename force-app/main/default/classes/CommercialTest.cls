@IsTest
private with sharing class CommercialTest {
    @TestSetup static void setup() {
        insert new Account(Name='Fictional Services');
    }

    private static Id customer() {
        return [SELECT Id FROM Account LIMIT 1].Id;
    }

    @IsTest static void emptyResults() {
        Map<String,Decimal> values=SalesDashboardController.overview();
        System.assertEquals(0,values.get('pipeline'));
        System.assertEquals(null,values.get('win'));
        System.assertEquals(null,values.get('achievement'));
        System.assert(SalesTargetService.current().isEmpty());
        System.assert(SalesInteractionController.timeline(null).isEmpty());
        System.assert(SalesInteractionController.timeline(UserInfo.getUserId()).isEmpty());
    }

    @IsTest static void riskProgressionAndLoss() {
        Opportunity deal=TestDataFactory.deal(customer(),'Prospecting',3000);
        deal.Discount_Percentage__c=25;
        insert deal;
        Opportunity saved=[SELECT Risk_Level__c, Last_Stage_Change__c FROM Opportunity WHERE Id=:deal.Id];
        System.assertEquals('High',saved.Risk_Level__c);
        System.assertNotEquals(null,saved.Last_Stage_Change__c);
        deal.StageName='Negotiation';
        deal.Discount_Percentage__c=10;
        update deal;
        System.assertEquals('Medium',[SELECT Risk_Level__c FROM Opportunity WHERE Id=:deal.Id].Risk_Level__c);
        deal.StageName='Closed Lost';
        System.assert(!Database.update(deal,false).isSuccess());
        deal.Loss_Reason__c='Timing';
        update deal;
        update deal;
        System.assertEquals(1,[SELECT COUNT() FROM Task WHERE WhatId=:deal.Id AND Subject='CRM | Revisit lost opportunity']);
        System.assertEquals(1,[SELECT COUNT() FROM Task WHERE WhatId=:deal.Id AND Subject='CRM | Review deal next steps']);
    }

    @IsTest static void rejectInvalidValues() {
        Opportunity negative=TestDataFactory.deal(customer(),'Prospecting',-1);
        Opportunity high=TestDataFactory.deal(customer(),'Qualification',100);
        high.Discount_Percentage__c=101;
        Opportunity low=TestDataFactory.deal(customer(),'Proposal',100);
        low.Discount_Percentage__c=-1;
        for(Database.SaveResult result : Database.insert(new List<Opportunity>{negative,high,low},false)) {
            System.assertEquals(false,result.isSuccess());
            System.assertEquals(StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,result.getErrors()[0].getStatusCode());
        }
        Sales_Target__c target=TestDataFactory.target();
        target.Target_Amount__c=0;
        System.assert(!Database.insert(target,false).isSuccess());
        target.Target_Amount__c=1;
        target.Period_End__c=Date.today().addDays(-1);
        System.assert(!Database.insert(target,false).isSuccess());
    }

    @IsTest static void revenueAndTargetBoundaries() {
        Id accountId=customer();
        Sales_Target__c target=TestDataFactory.target();
        insert target;
        Opportunity first=TestDataFactory.deal(accountId,'Closed Won',300);
        first.CloseDate=Date.today();
        Opportunity outside=TestDataFactory.deal(accountId,'Closed Won',7000);
        outside.CloseDate=Date.today().addDays(-1);
        insert new List<Opportunity>{first,outside,TestDataFactory.deal(accountId,'Closed Won',700),
            TestDataFactory.deal(accountId,'Prospecting',500)};
        System.assertEquals('Active',[SELECT Customer_Status__c FROM Account WHERE Id=:accountId].Customer_Status__c);
        System.assertEquals(3,[SELECT COUNT() FROM Task WHERE Subject='CRM | Onboard customer']);
        Test.startTest();
        Map<String,Decimal> metrics=SalesDashboardController.overview();
        Database.executeBatch(new TargetSnapshot(),25);
        Test.stopTest();
        System.assertEquals(50,metrics.get('achievement'));
        System.assertEquals(8000,metrics.get('won'));
        System.assertEquals(100,metrics.get('win'));
        System.assertEquals(500,metrics.get('pipeline'));
        System.assertEquals(50,metrics.get('expected'));
        System.assertEquals(1000,[SELECT Won_Revenue__c FROM Sales_Target__c WHERE Id=:target.Id].Won_Revenue__c);
        List<Opportunity> page=SalesDashboardController.pipeline(null);
        System.assertEquals(4,page.size());
        System.assertEquals(3,SalesDashboardController.pipeline(page[0].Id).size());
    }

    @IsTest static void productsAndActivities() {
        Id accountId=customer();
        Product2 product=new Product2(Name='Discovery',IsActive=true);
        insert product;
        Id book=Test.getStandardPricebookId();
        PricebookEntry price=new PricebookEntry(Pricebook2Id=book,Product2Id=product.Id,UnitPrice=120,IsActive=true);
        insert price;
        Opportunity deal=TestDataFactory.deal(accountId,'Qualification',0);
        deal.Pricebook2Id=book;
        insert deal;
        insert new OpportunityLineItem(OpportunityId=deal.Id,PricebookEntryId=price.Id,Quantity=3,UnitPrice=120);
        insert new Sales_Interaction__c(Account__c=accountId,Opportunity__c=deal.Id,Interaction_Type__c='Demo',
            Interaction_Date__c=System.now());
        insert new Event(Subject='Review',WhatId=deal.Id,StartDateTime=System.now(),DurationInMinutes=30);
        System.assertEquals(360,SalesDashboardController.products(deal.Id)[0].TotalPrice);
        Map<String,List<SObject>> activity=SalesInteractionController.timeline(deal.Id);
        System.assertEquals(1,activity.get('events').size());
        System.assertEquals(1,activity.get('interactions').size());
        System.assertEquals(1,SalesInteractionController.timeline(accountId).get('interactions').size());
        Account other=new Account(Name='No associated activity');
        insert other;
        System.assert(SalesInteractionController.timeline(other.Id).get('interactions').isEmpty());
    }

    @IsTest static void deniedAccess() {
        Id accountId=customer();
        User restricted=TestDataFactory.limitedUser();
        System.runAs(restricted) {
            Boolean blocked=false;
            try {
                SalesDashboardController.overview();
            } catch (QueryException expected) {
                blocked=true;
            }
            System.assert(blocked,'USER_MODE must reject missing read access');
            System.assertEquals(0,[SELECT COUNT() FROM Account WHERE Id=:accountId]);
        }
    }
}
