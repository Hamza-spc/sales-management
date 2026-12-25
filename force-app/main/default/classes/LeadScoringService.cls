public with sharing class LeadScoringService {
    private static Map<String, Scoring_Rule__mdt> rules = Scoring_Rule__mdt.getAll();
    private static Pattern email = Pattern.compile('^[^\\s@]+@[^\\s@]+\\.[^\\s@]+$');

    public class Result {
        @AuraEnabled public Integer score { get; set; }
        @AuraEnabled public String level { get; set; }
        @AuraEnabled public List<String> criteria { get; set; }

        public Result() {
            score = 0;
            criteria = new List<String>();
        }

        public void check(String key, String description, Boolean matches) {
            Integer points = rules.get(key).Points__c.intValue();
            if (matches) score += points;
            criteria.add((matches ? '+' + points : '0') + ' / ' + points + ' · ' + description);
        }
    }

    public static Integer threshold(String key) {
        return rules.get(key).Threshold__c.intValue();
    }

    @TestVisible
    private static String classify(Integer score) {
        return score >= threshold('Hot') ? 'Hot' : score >= threshold('Warm') ? 'Warm' : 'Cold';
    }

    public static Result evaluate(Lead prospect) {
        Result result = new Result();
        Date last = prospect.Last_Contact_Date__c;
        Integer days = threshold('RecentContact');
        Integer budget = threshold('Budget');
        result.check('Email', 'Valid email', prospect.Email != null && email.matcher(prospect.Email).matches());
        result.check('Phone', 'Phone supplied', String.isNotBlank(prospect.Phone));
        result.check('Budget', 'Budget ≥ ' + budget, prospect.Estimated_Budget__c >= budget);
        result.check('Timeframe', 'Purchase within 30 days', prospect.Purchase_Timeframe__c == 'Within 30 days');
        result.check('DecisionMaker', 'Decision maker', prospect.Decision_Maker__c == true);
        result.check('Company', 'Company supplied', String.isNotBlank(prospect.Company));
        result.check('RecentContact', 'Contact within ' + days + ' days',
            last != null && last <= Date.today() && last >= Date.today().addDays(-days));
        result.score = Math.max(0, Math.min(100, result.score));
        result.level = classify(result.score);
        return result;
    }

    @AuraEnabled(cacheable=true)
    public static Map<String, Object> explain(Id recordId) {
        Lead prospect = [
            SELECT Email, Phone, Company, Estimated_Budget__c, Purchase_Timeframe__c,
                   Decision_Maker__c, Last_Contact_Date__c
            FROM Lead WHERE Id = :recordId WITH USER_MODE
        ];
        Result result = evaluate(prospect);
        return new Map<String, Object>{
            'score' => result.score, 'level' => result.level, 'criteria' => result.criteria
        };
    }
}
