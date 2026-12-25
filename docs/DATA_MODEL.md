# Salesforce data model

```mermaid
erDiagram
    Campaign ||--o{ CampaignMember : includes
    Lead o|--o{ CampaignMember : prospect
    Contact o|--o{ CampaignMember : member
    Account o|--o{ Contact : employs
    Account o|--o{ Opportunity : buys
    Opportunity ||--o{ OpportunityLineItem : includes
    PricebookEntry ||--o{ OpportunityLineItem : prices
    Pricebook2 ||--o{ PricebookEntry : contains
    Product2 ||--o{ PricebookEntry : offered
    User ||--o{ Sales_Target__c : credited
    Account ||--o{ Sales_Interaction__c : customer
    Contact o|--o{ Sales_Interaction__c : participant
    Opportunity o|--o{ Sales_Interaction__c : deal
```

Conversion keeps the original Lead with IsConverted and ConvertedAccountId, ConvertedContactId and optionally ConvertedOpportunityId. No redundant prospect object or conversion junction is required. Task and Event use WhoId for a person and WhatId for a related business record. Users own records. Standard product, junction, user and campaign member interfaces stay available through related lists, Setup and native actions.

## Field inventory

Custom names below omit `__c`. Exact definitions live under `force-app/main/default/objects`.

| Object | Fields and meaning |
|---|---|
| Lead | Lead_Score number, Qualification_Level Cold/Warm/Hot, Estimated_Budget currency, Purchase_Timeframe picklist, Decision_Maker checkbox, Last_Contact_Date and Next_Follow_Up dates, Qualification_Notes and Customer_Needs long text, Qualified checkbox, Reminder_For date marker, Conversion_Rate formula |
| Account | Customer_Segment SMB/Mid-market/Enterprise, Customer_Priority Low/Medium/High, Customer_Status Prospect/Active/Inactive, Annual_Sales_Target currency |
| Opportunity | Risk_Level Low/Medium/High, Expected_Margin and Discount_Percentage percent, Competitor text, Loss_Reason picklist, Last_Stage_Change datetime, Win_Rate formula |
| User | Routing_Country text matched to Lead.Country |
| Sales_Target__c | Required Sales_Representative user lookup, Target_Amount currency, Period_Start and Period_End inclusive dates, Status Planned/Active/Completed. Won_Revenue and Snapshot_Date support Achievement formula |
| Sales_Interaction__c | Required Account lookup, Interaction_Type and Interaction_Date datetime. Optional Contact and Opportunity lookups, Notes long text, Outcome picklist and Next_Action text |
| Scoring_Rule__mdt | Points and Threshold numbers. Record DeveloperName identifies the rule |

Both custom objects use auto numbers, independent ownership, reports and private record access. Required lookups restrict parent deletion. Optional lookups can clear when a parent is deleted. A validation rule rejects cross-account interaction links. Master-detail would tie ownership, sharing and deletion to a parent. That would remove the independent controls needed here. Targets use a User lookup to apply credit over arbitrary periods. Ordinary tasks remain the actionable work queue.

Demo_Key is a unique external ID on Lead, Account, Contact, Product2, Opportunity and the two custom business objects. Its reserved prefix is `CI-LAB-V1-`. It is excluded from commercial layouts. Campaign keys and activity subjects use the same reserved namespace.
