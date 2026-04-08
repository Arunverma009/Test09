public class quoteLineToOppLineSync {

    public static void OppLineSync(List<QuoteLineItem>qliList, Map<Id,QuoteLineItem>oldMap, String triggerContext){ // Apexify -- Surya -- Ticket 87 -- Added oldmap param
       Map<Id,Id>qliIdVSOpli = new MAP<Id,Id>();
        SET<Id>quoteIds = new SET<Id>();
        for(QuoteLineItem qli : qliList){
            // Apexify -- Surya -- Start-- Ticket 87 -- Error while changing description when opporunity is already synced
            QuoteLineItem oldMapQli;
            if(oldMap != null && triggerContext == 'UPDATE'){
                oldMapQli = (QuoteLineItem) trigger.oldmap.get(qli.Id);
                if(oldMapQli.varcpq__DH_Line__c != qli.varcpq__DH_Line__c || oldMapQli.varcpq__Unit_Cost__c != qli.varcpq__Unit_Cost__c ||
                   oldMapQli.Term_Start_Date__c != qli.Term_Start_Date__c || oldMapQli.Term_End_Date__c != qli.Term_End_Date__c){
                    quoteIds.add(qli.QuoteId);
                }
                else{
                    continue;
                }
            }
            else {
                quoteIds.add(qli.QuoteId);
            }
             // Apexify -- Surya -- End-- Ticket 87 -- Error while changing description when opporunity is already synced
            System.debug('qli.OpportunityLineItemId After Insertion'+qli.OpportunityLineItemId);
            // Apexify -- Surya -- End-- Ticket 87 -- Commented the below line -- Error while changing description when opporunity is already synced
            //quoteIds.add(qli.QuoteId); 
        }
        
        SET<Id>syncedQuotesIds = new SET<Id>();
        List<Quote>syncedQuotes = [SELECT Id,Name,Status,QuoteNumber, IsSyncing FROM Quote WHERE Id IN :quoteIds AND IsSyncing = true AND 
                                  Status != 'Sales Order Created'];
       
        if(!syncedQuotes.isEmpty()){
        for(Quote synQt : syncedQuotes){
          System.debug('synQt.QuoteNumber----------------------->'+synQt.QuoteNumber);
          System.debug('synQt.IsSyncing'+synQt.IsSyncing);
           syncedQuotesIds.add(synQt.Id);
        }
        }
        List<QuoteLineItem> qliItems = [Select Id,QuoteId,OpportunityLineItemId,varcpq__DH_Line__c,UnitPrice,varcpq__Unit_Cost__c,Quantity,Term_Start_Date__c,Term_End_Date__c
                                       FROM QuoteLineItem Where QuoteId IN :syncedQuotesIds];
        
        for(QuoteLineItem quoteLines : qliItems){
            if(quoteLines.OpportunityLineItemId != null){
                System.debug('quoteLines.OpportunityLineItemId------------------->'+quoteLines.OpportunityLineItemId);
               qliIdVSOpli.put(quoteLines.Id,quoteLines.OpportunityLineItemId); 
            }
        }
        
        LIST<OpportunityLineItem> oppLiToUpdate = new LIST<OpportunityLineItem>(); 
        for(QuoteLineItem qli : qliItems ){
            if(qliIdVSOpli.containsKey(qli.Id)){
               opportunityLineItem oppLi = new opportunityLineItem();
                oppLi.Id = qliIdVSOpli.get(qli.Id);
                oppLi.varcpq__Unit_Cost__c = qli.varcpq__Unit_Cost__c;
                oppLi.varcpq__DH_Line__c =  Math.ceil(qli.varcpq__DH_Line__c);
                oppLi.Term_Start_Date__c = qli.Term_Start_Date__c;
                oppLi.Term_End_Date__c = qli.Term_End_Date__c;
                oppLi.UnitPrice  = qli.UnitPrice;
                oppLi.Quantity = qli.Quantity;
                oppLiToUpdate.add(oppLi);
            }
        }
        
        if(!oppLiToUpdate.isEmpty()){
            system.debug('getting updated');
            UPDATE oppLiToUpdate;
        }
        
       
    }
   
    
}