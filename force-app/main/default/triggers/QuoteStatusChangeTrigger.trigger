trigger QuoteStatusChangeTrigger on Quote (before update) {
    
    System.debug('===== QuoteStatusChangeTrigger STARTED =====');
    System.debug('Number of records: ' + Trigger.new.size());
    
    // Call validation method from service class
    QuoteProductTypeService.validateQuoteStatusChange(Trigger.new, Trigger.oldMap);
    
    System.debug('===== QuoteStatusChangeTrigger COMPLETED =====');
}