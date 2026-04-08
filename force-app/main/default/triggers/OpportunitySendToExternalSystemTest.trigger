trigger OpportunitySendToExternalSystemTest on Opportunity (after insert) {
    
    OpportunitySendToExternalSystem.sendOpportunities(trigger.new);

}