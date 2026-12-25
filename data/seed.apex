// Execute once per lab via npm run seed. Replays only insert missing fixtures.
Organization org = [SELECT OrganizationType FROM Organization LIMIT 1];
System.assertEquals('Developer Edition', org.OrganizationType, 'Developer lab required');
String prefix = 'CI-LAB-V1-';
String filter = prefix + '%';
Date today = Date.today();
List<String> brands = 'Cobalt Finch|Aster Quay|Violet Harbor|Hazel Bridge|Solis Grove|Atlas Grove|Beryl Nest|Ivory Delta|Amber Field|Kite Crest|Opal River|Nova Fern|Slate Vale|Orchid Ridge|Pine Thread|Cedar Port|Azure Vale|Maple Circuit|Lunar Glass|Indigo Mills'.split('\\|');
List<String> industries = new List<String>{'Technology','Consulting','Manufacturing','Retail','Energy'};
List<String> sources = new List<String>{'Web','Phone Inquiry','Partner Referral','Other'};
List<String> given = new List<String>{'Lina','Noah','Amina','Elio','Iris','Milo','Anya','Nadia','Luc','Yara'};
List<String> families = new List<String>{'Lenoir','Mercier','Morel','Marchand','Caron','Boyer','Perrin','Renard','Roux','Dumas'};
List<String> stages = new List<String>{'Prospecting','Qualification','Needs Analysis','Proposal','Negotiation','Closed Won','Closed Lost'};
List<String> services = new List<String>{'Cloud readiness workshop','Integration sprint','Analytics subscription','Data migration package','Service desk license','Security review','Architecture advisory','CRM implementation','Team enablement','Managed support'};
List<String> losses = new List<String>{'Timing','Competitor','Budget','Poor fit'};
Set<String> existing = new Set<String>();
for (Lead row : [SELECT Demo_Key__c FROM Lead WHERE Demo_Key__c LIKE :filter]) existing.add(row.Demo_Key__c);
List<Lead> leads = new List<Lead>();
for (Integer i = 0; i < 50; i++) {
    String key = prefix+'L'+i;
    if (existing.contains(key)) continue;
    Integer level = Math.mod(i,3);
    leads.add(new Lead(Demo_Key__c=key, FirstName=given[Math.mod(i,10)], LastName=families[i/10]+'-Prospect',
        Company='Lumen '+brands[Math.mod(i,20)]+' '+i, Industry=industries[Math.mod(i,5)],
        Email='prospect'+i+'@example.invalid', LeadSource=sources[Math.mod(i,4)],
        Phone=level==0 ? null : '+1 202-555-01'+(10+i), Country='France',
        Estimated_Budget__c=level==0 ? 4000 : 12000+i*400, Decision_Maker__c=level==2,
        Purchase_Timeframe__c=level==2 ? 'Within 30 days' : '31-90 days',
        Last_Contact_Date__c=level==2 ? today.addDays(-3) : null,
        Next_Follow_Up__c=level==1 ? today.addDays(-2) : null));
}
insert leads;
String marker = prefix+'Tech Forum';
List<Campaign> campaigns = [SELECT Id FROM Campaign WHERE Name=:marker AND Description=:marker];
if (campaigns.isEmpty()) {
    campaigns.add(new Campaign(Name=marker,Description=marker,IsActive=true,StartDate=today.addDays(-15)));
    insert campaigns;
}
Id campaignId = campaigns[0].Id;
Set<Id> members = new Set<Id>();
for (CampaignMember member : [SELECT LeadId FROM CampaignMember WHERE CampaignId=:campaignId]) members.add(member.LeadId);
List<CampaignMember> invites = new List<CampaignMember>();
for (Lead row : [SELECT Id FROM Lead WHERE Demo_Key__c LIKE :filter AND IsConverted=false]) {
    if (!members.contains(row.Id)) invites.add(new CampaignMember(CampaignId=campaignId,LeadId=row.Id));
}
insert invites;

Map<String,Account> accounts = new Map<String,Account>();
for (Account row : [SELECT Id, Demo_Key__c FROM Account WHERE Demo_Key__c LIKE :filter]) accounts.put(row.Demo_Key__c,row);
List<Account> clients = new List<Account>();
List<String> segments = new List<String>{'SMB','Mid-market','Enterprise'};
for (Integer i=0; i<20; i++) {
    String key=prefix+'A'+i;
    if (accounts.containsKey(key)) continue;
    Account client=new Account(Name=brands[i]+' Solutions',Demo_Key__c=key,Industry=industries[Math.mod(i,5)],
        Customer_Segment__c=segments[Math.mod(i,3)],Annual_Sales_Target__c=60000+i*5000);
    clients.add(client);
    accounts.put(key,client);
}
insert clients;
Map<String,Contact> people = new Map<String,Contact>();
for (Contact row : [SELECT Id, Demo_Key__c FROM Contact WHERE Demo_Key__c LIKE :filter]) people.put(row.Demo_Key__c,row);
List<Contact> contacts = new List<Contact>();
for (Integer i=0; i<35; i++) {
    String key=prefix+'C'+i;
    if (people.containsKey(key)) continue;
    Contact person=new Contact(FirstName=given[Math.mod(i,10)],LastName=families[5+i/10],Demo_Key__c=key,
        Email='buyer'+i+'@example.invalid',AccountId=accounts.get(prefix+'A'+Math.mod(i,20)).Id);
    contacts.add(person);
    people.put(key,person);
}
insert contacts;
Pricebook2 book = [SELECT Id, IsActive FROM Pricebook2 WHERE IsStandard=true LIMIT 1];
if (!book.IsActive) {
    book.IsActive=true;
    update book;
}
Map<String,Product2> catalog = new Map<String,Product2>();
for (Product2 row : [SELECT Id, Demo_Key__c FROM Product2 WHERE Demo_Key__c LIKE :filter]) catalog.put(row.Demo_Key__c,row);
List<Product2> products = new List<Product2>();
for(Integer i=0;i<10;i++) {
    String key=prefix+'P'+i;
    if (catalog.containsKey(key)) continue;
    Product2 product=new Product2(Name=services[i],ProductCode=key,Demo_Key__c=key,IsActive=true);
    products.add(product);
    catalog.put(key,product);
}
insert products;
Map<Id,PricebookEntry> entries = new Map<Id,PricebookEntry>();
for (PricebookEntry row : [SELECT Id, Product2Id, UnitPrice FROM PricebookEntry
        WHERE Pricebook2Id=:book.Id AND Product2.Demo_Key__c LIKE :filter]) entries.put(row.Product2Id,row);
List<PricebookEntry> prices = new List<PricebookEntry>();
for(Integer i=0;i<10;i++){
    Id productId=catalog.get(prefix+'P'+i).Id;
    if(entries.containsKey(productId)) continue;
    PricebookEntry price=new PricebookEntry(Product2Id=productId,Pricebook2Id=book.Id,UnitPrice=1250+i*850,IsActive=true);
    entries.put(productId,price);
    prices.add(price);
}
insert prices;
Map<String,Opportunity> deals = new Map<String,Opportunity>();
for (Opportunity row : [SELECT Id,Demo_Key__c FROM Opportunity WHERE Demo_Key__c LIKE :filter]) deals.put(row.Demo_Key__c,row);
List<Opportunity> opportunities = new List<Opportunity>();
for(Integer i=0;i<40;i++){
    String key=prefix+'O'+i;
    if(deals.containsKey(key)) continue;
    Integer stage=Math.mod(i,7);
    Opportunity deal=new Opportunity(Name=brands[Math.mod(i,20)]+' / '+services[Math.mod(i,10)]+' / '+(1+i/20),
        Demo_Key__c=key,AccountId=accounts.get(prefix+'A'+Math.mod(i,20)).Id,Pricebook2Id=book.Id,
        CloseDate=today.addDays(stage>=5 ? -i*3 : i*2-3), StageName=stages[stage],
        Loss_Reason__c=stage==6 ? losses[Math.mod(i,4)] : null,
        Discount_Percentage__c=Math.mod(i*7,31),Expected_Margin__c=20+Math.mod(i,28));
    opportunities.add(deal);
    deals.put(key,deal);
}
insert opportunities;
List<OpportunityLineItem> lines = new List<OpportunityLineItem>();
for(Opportunity deal : opportunities){
    Integer i=Integer.valueOf(deal.Demo_Key__c.substringAfter(prefix+'O'));
    PricebookEntry price=entries.get(catalog.get(prefix+'P'+Math.mod(i,10)).Id);
    lines.add(new OpportunityLineItem(OpportunityId=deal.Id,PricebookEntryId=price.Id,
        Quantity=2+Math.mod(i,7),UnitPrice=price.UnitPrice*(1-deal.Discount_Percentage__c/100)));
}
insert lines;
for(Sales_Interaction__c row : [SELECT Demo_Key__c FROM Sales_Interaction__c WHERE Demo_Key__c LIKE :filter]) existing.add(row.Demo_Key__c);
List<Sales_Interaction__c> notes=new List<Sales_Interaction__c>();
for(Integer i=0;i<20;i++){
    String key=prefix+'I'+i;
    if(existing.contains(key)) continue;
    notes.add(new Sales_Interaction__c(Demo_Key__c=key,Account__c=accounts.get(prefix+'A'+i).Id,
        Opportunity__c=deals.get(prefix+'O'+i).Id, Contact__c=people.get(prefix+'C'+i).Id,
        Interaction_Type__c=Math.mod(i,2)==0 ? 'Demo':'Workshop', Interaction_Date__c=System.now().addDays(-i),
        Outcome__c=Math.mod(i,3)==0 ? 'Pending':'Positive',Notes__c='Reviewed '+services[Math.mod(i,10)],
        Next_Action__c='Share scope and book a sponsor review'));
}
insert notes;
for(Task row : [SELECT Subject FROM Task WHERE Subject LIKE :filter ALL ROWS]) existing.add(row.Subject);
for(Event row : [SELECT Subject FROM Event WHERE Subject LIKE :filter ALL ROWS]) existing.add(row.Subject);
List<Task> tasks=new List<Task>();
List<Event> meetings=new List<Event>();
for(Integer i=0;i<60;i++){
    Id parent=deals.get(prefix+'O'+Math.mod(i,40)).Id;
    String subject=prefix+i+' '+(i>=40 ? 'Scope review' : Math.mod(i,2)==0 ? 'Call sponsor' : 'Email proposal');
    if(existing.contains(subject)) continue;
    if(i>=40){
        meetings.add(new Event(WhatId=parent,Subject=subject,StartDateTime=System.now().addDays(i-50),DurationInMinutes=45));
    } else {
        tasks.add(new Task(WhatId=parent,Subject=subject,ActivityDate=today.addDays(i-20),
            Status=i<12 ? 'Completed':'Not Started',Priority='Normal'));
    }
}
insert tasks;
insert meetings;
for(Sales_Target__c row : [SELECT Demo_Key__c FROM Sales_Target__c WHERE Demo_Key__c LIKE :filter]) existing.add(row.Demo_Key__c);
List<Sales_Target__c> targets=new List<Sales_Target__c>();
for(Integer i=-2;i<2;i++){
    Date start=today.toStartOfMonth().addMonths(i);
    String key=prefix+'T'+String.valueOf(start);
    if(existing.contains(key)) continue;
    targets.add(new Sales_Target__c(Demo_Key__c=key,Sales_Representative__c=UserInfo.getUserId(),
        Status__c=i==0 ? 'Active':i<0 ? 'Completed':'Planned',Period_Start__c=start,
        Period_End__c=start.addMonths(1).addDays(-1),Target_Amount__c=45000+5000*i));
}
insert targets;
Database.executeBatch(new TargetSnapshot(),25);
