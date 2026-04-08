public class OpportunityLineItemHandler {
    public static void OpportunityLineItemHandler(List<OpportunityLineItem> newList) 
    {
        Set<Id> oppIds = new Set<Id>();
        for(OpportunityLineItem oli: newList)
        {
           oppIds.add(oli.OpportunityId);
        }
        Map<Id, Opportunity> oppMap = new Map<Id, Opportunity>([
        SELECT Id, Account.Client_Contact__c, Account.Client_Contact__r.Email 
        FROM Opportunity 
        WHERE Id IN :oppIds
        ]);
        //Map<Id,Opportunity> oppMap = new Map<Id,Opportunity>([Select Id,Account.Client_Contact__c,Account.Client_Contact__r.Email from Opportunity where Id IN:oppIds]);
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(OpportunityLineItem oli: newList)
        {
            Opportunity opp = oppMap.get(oli.OpportunityId);
            if(opp!=null && opp.Account.Client_Contact__c!= null)
            {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[]{opp.Account.Client_Contact__r.Email});
                email.setSubject('New Opportunity Line Item Created');
                email.setPlainTextBody('A new opportunity line item has been created for your account.');
                emails.add(email);
            }
        }
        if(!emails.isEmpty())
        {
          Messaging.sendEmail(emails);
        }

    }

    public static void insertQuotation(List<OpportunityLineItem> oliList)
    {
        Set<Id> opportunityIds = new Set<Id>();

        // Collect the Opportunity IDs from the new line items
        for (OpportunityLineItem oli : oliList) {
            opportunityIds.add(oli.OpportunityId);
        }
    
        // Query the Opportunities to get necessary details for creating Quotes
        List<Opportunity> opportunities = [SELECT Id, Name, AccountId, CloseDate FROM Opportunity WHERE Id IN :opportunityIds];
    
        List<Quote> quotesToInsert = new List<Quote>();
    
        // Create a Quote for each Opportunity
        for (Opportunity opp : opportunities) {
            Quote quote = new Quote(
                OpportunityId = opp.Id,
                Name = opp.Name + ' Quote',
                //AccountId = opp.AccountId,
                ExpirationDate = opp.CloseDate
            );
            quotesToInsert.add(quote);
        }
    
        // Insert the Quotes
        if (!quotesToInsert.isEmpty()) {
            insert quotesToInsert;
        }
    }


    public static void deleteOpportunityLineItemDeleteOpportunity(List <OpportunityLineItem> oliList)
    {
        Set<Id> oppIds = new Set<Id>();
        for(OpportunityLineItem oli: oliList)
        {
          oppIds.add(oli.opportunityId);
        }
        List<Opportunity> oppsToDelete = [SELECT Id FROM Opportunity WHERE Id IN :oppIds];
        if(!oppsToDelete.isEmpty())
        {
            delete oppsToDelete;
        }
    }

    public static void createAsset(List<OpportunityLineItem> oliList)
    {
        List<asset> assetList = new List<asset>();
        Set<id> OppIds = new Set<id>();
        for(OpportunityLineItem Oli:oliList){
            OppIds.add(Oli.opportunityid);
         }
         Map<Id,String> oppMap = new Map<Id,String>();
         List<Opportunity> oppList = [Select Id,accountId from Opportunity where Id In:OppIds];
        for(Opportunity Opp: oppList){
                Oppmap.put(Opp.Id,Opp.accountId);
        }
        for(OpportunityLineItem oli:oliList){
                Asset newAsset = new asset();
                newAsset.name = oli.Name;
                newAsset.AccountId= OppMap.get(oli.OpportunityId);
                assetList.add(newAsset);
            }
            if(!assetList.isEmpty())
            {
              insert assetList;
            }      
        }
        
    }