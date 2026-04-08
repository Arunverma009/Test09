trigger AccountSalesforceToSalesforceTrigger on Account (after insert) {
    if(Trigger.isAfter && Trigger.isInsert)
    {
        AccountSalesforceToSalesforce.sendAccountSalesforceToSalesforce(Trigger.new);
    }
    

}