@IsTest
private class LeadLifecycleTest {
    @IsTest static void boundariesAndDates() {
        System.assertEquals('Cold',LeadScoringService.classify(39));
        System.assertEquals('Warm',LeadScoringService.classify(40));
        System.assertEquals('Warm',LeadScoringService.classify(69));
        System.assertEquals('Hot',LeadScoringService.classify(70));
        Lead row = TestDataFactory.prospect(1);
        System.assertEquals(100,LeadScoringService.evaluate(row).score);
        row.Last_Contact_Date__c=Date.today().addDays(-30);
        System.assertEquals(100,LeadScoringService.evaluate(row).score);
        row.Last_Contact_Date__c=Date.today().addDays(-31);
        System.assertEquals(95,LeadScoringService.evaluate(row).score);
        row.Last_Contact_Date__c=Date.today().addDays(1);
        row.Email='invalid';
        row.Estimated_Budget__c=9999;
        System.assertEquals(60,LeadScoringService.evaluate(row).score);
        System.assertEquals(0,LeadScoringService.evaluate(new Lead()).score);
    }

    @IsTest static void bulkReclassification() {
        List<Lead> rows = new List<Lead>();
        for (Integer i=0;i<200;i++) rows.add(new Lead(LastName='Prospect'+i,Company='Lab'+i));
        Test.startTest();
        insert rows;
        System.assertEquals(200,[SELECT COUNT() FROM Lead WHERE Lead_Score__c=10]);
        for (Lead row : rows) {
            row.Estimated_Budget__c=10000;
            row.Phone='5550100';
        }
        update rows;
        Test.stopTest();
        System.assertEquals(200,[SELECT COUNT() FROM Lead WHERE Qualification_Level__c='Warm']);
        System.assertEquals(0,[SELECT COUNT() FROM Task]);
    }

    @IsTest static void oneHotTaskAcrossReentry() {
        Lead row = TestDataFactory.prospect(2);
        insert row;
        row.Decision_Maker__c=false;
        row.Estimated_Budget__c=0;
        update row;
        row.Decision_Maker__c=true;
        row.Estimated_Budget__c=10000;
        update row;
        Map<String,Object> result=LeadScoringService.explain(row.Id);
        System.assertEquals(7,((List<String>)result.get('criteria')).size());
        System.assertEquals('Hot',result.get('level'));
        List<Task> actions=[SELECT Priority,ActivityDate,OwnerId FROM Task WHERE WhoId=:row.Id];
        System.assertEquals(1,actions.size());
        System.assertEquals('High',actions[0].Priority);
        System.assertEquals(Date.today().addDays(1),actions[0].ActivityDate);
        System.assertEquals(UserInfo.getUserId(),actions[0].OwnerId);
        System.assertEquals(1,SalesInteractionController.timeline(row.Id).get('tasks').size());
    }

    @IsTest static void hotImportAndScheduling() {
        List<Lead> rows=new List<Lead>();
        for(Integer i=0;i<50;i++) rows.add(TestDataFactory.prospect(i));
        insert rows;
        System.assertEquals(50,[SELECT COUNT() FROM Task WHERE Subject='CRM | Contact hot lead']);
        Test.startTest();
        Id jobId=System.schedule('CRM test job','0 0 2 * * ?',new LeadScoreRefresh());
        System.assertNotEquals(null,jobId);
        Test.stopTest();
    }

    @IsTest static void validateQualificationAndBudget() {
        Lead missing=new Lead(LastName='Missing',Company='Incomplete',Qualified__c=true);
        Lead negative=TestDataFactory.prospect(3);
        negative.Estimated_Budget__c=-1;
        Database.SaveResult[] results=Database.insert(new List<Lead>{missing,negative},false);
        for (Database.SaveResult result : results) {
            System.assertEquals(false,result.isSuccess());
            System.assertEquals(StatusCode.FIELD_CUSTOM_VALIDATION_EXCEPTION,result.getErrors()[0].getStatusCode());
        }
    }

    @IsTest static void nativeConversionReusesMatches() {
        Lead row=TestDataFactory.prospect(4);
        row.Qualified__c=true;
        row.Customer_Needs__c='Data migration';
        row.Qualification_Notes__c='Budget confirmed';
        insert row;
        Account customer = new Account(Name=row.Company);
        insert customer;
        Contact person=new Contact(LastName=row.LastName,AccountId=customer.Id);
        insert person;
        Database.LeadConvert request=new Database.LeadConvert();
        request.setLeadId(row.Id);
        request.setAccountId(customer.Id);
        request.setContactId(person.Id);
        request.setConvertedStatus([SELECT MasterLabel FROM LeadStatus WHERE IsConverted=true LIMIT 1].MasterLabel);
        Test.startTest();
        Database.LeadConvertResult result=Database.convertLead(request);
        Test.stopTest();
        System.assert(result.isSuccess());
        System.assertEquals(customer.Id,result.getAccountId());
        System.assertEquals(person.Id,result.getContactId());
        System.assertNotEquals(null,result.getOpportunityId());
        System.assertEquals(1,[SELECT COUNT() FROM Account]);
        System.assertEquals(1,[SELECT COUNT() FROM Contact]);
        System.assertEquals(100,SalesDashboardController.overview().get('conversion'));
    }

    @IsTest static void batchRepairsStaleValues() {
        Lead row=TestDataFactory.prospect(10);
        insert row;
        LeadScoreRefresh job=new LeadScoreRefresh();
        System.assertNotEquals(null,job.start(null));
        row.Lead_Score__c=1;
        Test.startTest();
        job.execute(null,new List<Lead>{row});
        job.finish(null);
        Test.stopTest();
        System.assertEquals(100,[SELECT Lead_Score__c FROM Lead WHERE Id=:row.Id].Lead_Score__c);
    }
}
