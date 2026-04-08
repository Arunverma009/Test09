trigger PositionTrigger on Position__c (before insert) {
    if(Trigger.isBefore && Trigger.isInsert)
    {
        PositionHandler.updateField(Trigger.new);
    }
    
}