trigger OpportunityTrigger on Opportunity (before insert,after insert,before update,after update,before delete,after delete,after undelete) {
   if(Trigger.isBefore && Trigger.isInsert)
   {
    //OpportunityHandler.updateDescription(Trigger.new);
    //OpportunityHandler.amountCannotBeNull(Trigger.new);
   }
   if(Trigger.isBefore && Trigger.isUpdate)
   {
    //OpportunityHandler.popluateOppClosedLostReason(Trigger.new);
   }

   if(Trigger.isBefore && (Trigger.isInsert|| Trigger.isUpdate))
   {
    //OpportunityHandler.updateDescriptionStage(Trigger.new);
   }
   if(Trigger.isBefore && Trigger.isDelete)
   {

    // OpportunityHandler.stageIsClosedPreventDeletion(Trigger.old);
   }
   if(trigger.isBefore && Trigger.isInsert)
   {
     //OpportunityLineItemHandler.forPricebook(trigger.new);
   }
   if(Trigger.isAfter && Trigger.isInsert)
   {
      // OpportunityHandler.recentOpportunityAmount(Trigger.new); 
       OpportunityHandler.insertOpportunityLineItemWithProduct(Trigger.new);        
   }
   if(Trigger.isAfter && (Trigger.isInsert|| Trigger.isUpdate|| Trigger.isUndelete))
   {
     // OpportunityHandler.updateOpportunityAmount(Trigger.new);
   }
   if(Trigger.isAfter && Trigger.isDelete)
   {
      //OpportunityHandler.updateOpportunityAmount(Trigger.old);
   }
   if(Trigger.isAfter && Trigger.isUpdate)
   {
   // OpportunityHandler.createTask(Trigger.new);  
      //OpportunityHandler.mutlipicklistChange(Trigger.new);
      OpportunityHandler.statusChangeSendEmailTemplate(Trigger.new,Trigger.oldmap);
   }

}