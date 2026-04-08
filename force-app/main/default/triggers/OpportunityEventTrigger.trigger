trigger OpportunityEventTrigger on Opportunity_Created__e (after insert) {
    for (Opportunity_Created__e eventRecord : Trigger.new) {
        OpportunityEventHandler.sendToWebhook(
            eventRecord.OpportunityId__c,
            eventRecord.Name__c,
            eventRecord.Amount__c,
            eventRecord.Stage__c
        );
    }
}