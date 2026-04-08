trigger Opportunity1trigger on Opportunity (after insert) {
    List<Opportunity_Created__e	> events = new List<Opportunity_Created__e>();

    for (Opportunity opp : Trigger.new) {
        events.add(new Opportunity_Created__e(
            OpportunityId__c = opp.Id,
            Name__c = opp.Name,
            Amount__c = opp.Amount,
            Stage__c = opp.StageName
        ));
    }

    EventBus.publish(events);
}