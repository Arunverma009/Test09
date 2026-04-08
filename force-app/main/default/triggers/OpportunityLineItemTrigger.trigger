trigger OpportunityLineItemTrigger on OpportunityLineItem(after insert,after delete) {
    if(Trigger.isAfter && Trigger.isInsert)
    {
      //OpportunityLineItemHandler.OpportunityLineItemHandler(Trigger.new);
        OpportunityLineItemHandler.insertQuotation(Trigger.new);  
        OpportunityLineItemHandler.createAsset(Trigger.New);
      
    }
    if(Trigger.isAfter && Trigger.isDelete)
    {
     // OpportunityLineItemHandler.deleteOpportunityLineItemDeleteOpportunity(Trigger.old);
    }
   

}