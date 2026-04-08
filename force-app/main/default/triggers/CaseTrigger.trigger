trigger CaseTrigger on Case (before insert,after Insert,after update) {
   if(Trigger.isBefore && Trigger.isInsert)
   {
      CaseHandler.fieldUpdate(Trigger.new);
      
   }
   
   if(Trigger.isAfter && Trigger.isInsert)
   {
    
      CaseHandler.latestCaseNumberOnAccount(Trigger.new);
   }
   if(Trigger.isAfter &&(Trigger.isInsert||Trigger.isUpdate))
   {
      CaseHandler.recordTypeCount(Trigger.new);
   }
}