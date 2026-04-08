trigger LeadTrigger on Lead (before insert) {
    if(Trigger.isBefore && Trigger.isInsert)
    {
        //LeadHandler.fieldUpdate(Trigger.new);     
       // LeadHandler.sendPdf(Trigger.new);  
    }
    if(trigger.isAfter && Trigger.isInsert)
    {
        LeadHandler.convertLeadToAccConOpp(Trigger.new);
    }

}