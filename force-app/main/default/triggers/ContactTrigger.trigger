trigger ContactTrigger on Contact (after insert,before insert,before update,after update) {
    if(Trigger.isAfter  && Trigger.isInsert)
    {
        //ContactHandler.sendEmailOnCreationOfContact(Trigger.new);
         //ContactHandler.sendEmailTemplate(Trigger.new);
    }
    if(Trigger.isAfter && Trigger.isUpdate)
    {
        ContactHandler.contactUpdatePopOnAccount(Trigger.new);
    }
    if(Trigger.isBefore && (Trigger.isInsert ||Trigger.isUpdate))
    {
       //ContactHandler.preventDuplicate(Trigger.new);
       //ContactHandler.preventDuplicateEmailandPhone(Trigger.new);
         
    }

}