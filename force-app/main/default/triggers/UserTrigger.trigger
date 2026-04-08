trigger UserTrigger on User (after insert) {
    if(Trigger.isAfter && Trigger.isInsert)
    {
        UserHandler.publicGroupAdd(Trigger.new);
    }

}