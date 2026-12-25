trigger LeadTrigger on Lead (before insert, before update) {
    LeadTriggerHandler.score(Trigger.new);
}
