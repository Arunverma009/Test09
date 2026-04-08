trigger ContactEmailChangeTrigger on Contact (after update) {
    if(Trigger.isAfter && Trigger.isUpdate){
        ContactEmailHandler.emailChange(Trigger.new, Trigger.oldMap);
    }
    
}