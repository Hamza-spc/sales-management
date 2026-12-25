@IsTest
public class TestDataFactory {
    public static Lead prospect(Integer index) {
        return new Lead(LastName='Example'+index, Company='Lab '+index,
            Email='buyer'+index+'@example.invalid', Phone='5550100', Estimated_Budget__c=10000,
            Purchase_Timeframe__c='Within 30 days', Decision_Maker__c=true, Last_Contact_Date__c=Date.today());
    }

    public static Opportunity deal(Id accountId, String stage, Decimal amount) {
        return new Opportunity(Name='Integration '+stage, AccountId=accountId, StageName=stage,
            Amount=amount, CloseDate=Date.today().addDays(14));
    }

    public static Sales_Target__c target() {
        return new Sales_Target__c(Sales_Representative__c=UserInfo.getUserId(), Status__c='Active',
            Target_Amount__c=2000, Period_Start__c=Date.today(), Period_End__c=Date.today().addDays(14));
    }

    public static User limitedUser() {
        User u = new User(LastName='Restricted', Alias='limited', Email='restricted@example.invalid',
            Username='limited.'+UserInfo.getOrganizationId()+'.'+DateTime.now().getTime()+'@example.invalid',
            TimeZoneSidKey='Europe/Paris', LocaleSidKey='en_US', EmailEncodingKey='UTF-8',
            LanguageLocaleKey='en_US', ProfileId=[SELECT Id FROM Profile
                WHERE Name='Minimum Access - Salesforce' LIMIT 1].Id);
        insert u;
        return u;
    }
}
