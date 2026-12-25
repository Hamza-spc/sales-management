public inherited sharing class LeadTriggerHandler {
    // Before-save assignments also repair attempts to overwrite derived fields.
    public static void score(List<Lead> prospects) {
        for (Lead prospect : prospects) {
            if (prospect.IsConverted) continue;
            LeadScoringService.Result result = LeadScoringService.evaluate(prospect);
            prospect.Lead_Score__c = result.score;
            prospect.Qualification_Level__c = result.level;
        }
    }
}
