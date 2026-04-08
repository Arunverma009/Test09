public class OpportunityHandler {
    public static void updateDescription(List <Opportunity> oppList)
    {
       if(!OppList.isEmpty())
       {
         for(Opportunity opp: oppList)
         {
            if(opp.Amount!=null && opp.Amount>100000)
            {
                opp.Description='Hot Opportunity';
            }
         }
       }   
 
    }
     public static void amountCannotBeNull(List<Opportunity> oppList)
     {
      for(Opportunity opp: oppList)
      {
         if(opp.Amount == null)
         {
          opp.Amount.addError(label.Opp);
         }
      }
     }

    public static void popluateOppClosedLostReason(List<Opportunity> oppList)
    {

      for(Opportunity opp: oppList)
      {
         if(opp.StageName == 'Closed Lost' && opp.Closed_Lost_Reason__c==null)
         {
          opp.addError(label.Closed_Lost_Reason);
         }
      }
    }

    public static void recentOpportunityAmount(List<Opportunity> oppList){
    List<Account> accList = new List<Account>();
    if(!OppList.isEmpty())
    {
      
      for(Opportunity opp: oppList)
      {
        if(opp.AccountId!=null)
        {
          Account acc = new Account();
          acc.Recent_Opportunity__c = opp.Amount;
          acc.Id = opp.AccountId;
          accList.add(acc);
        }
      }
    }
    if(!accList.isEmpty())
    {
      update accList;
    }

    }

    public static void updateDescriptionStage(List<Opportunity> oppList)
    {
      if(!oppList.isEmpty())
      {
        for(Opportunity opp: oppList)
        {
          if(opp.StageName == 'Closed Won')
          {
           opp.Description = 'Opp is Closed Won';
          }
          else if(opp.StageName == 'Closed Lost')
          {
           opp.Description = 'Opp is Closed Lost';
          }
          else {
           opp.Description = 'Opp is Open';
          }  
        }
      }
    }

    public static void stageIsClosedPreventDeletion(List<Opportunity> oppList)
    {
      Set<Id> accIds = new Set<Id>();
      for(profile pro:[Select Id,name from profile where name='System Administrator'])
      {
        accIds.add(pro.Id);
      }
      for(Opportunity opp: oppList) 
      {
        //System.debug('accIds'+accIds);
        //System.debug('accIds'+UserInfo.getProfileId());
         if(!accIds.contains(UserInfo.getProfileId()) && opp.StageName =='Closed Lost' )
         {
          opp.addError('Only System Admin can delete the record.');
         }
      }
    }

    public static void createTask(List<Opportunity> oppList)
    {
      List<Task> newTaskList = new List<Task>();
      for(Opportunity opp: oppList)
      {
        Task newTask = new Task();
        newTask.Subject = 'New Task is created';
        newTask.Status ='Not Started';  
        newTask.WhatId=opp.Id;
        newTask.OwnerId = UserInfo.getUserId();
        newTaskList.add(newTask);
      }
      if(!newTaskList.isEmpty())
      {
        insert newTaskList;

      }
    }

    public static void insertOpportunityLineItemWithProduct(List <Opportunity> oppList)
    {
      List<OpportunityLineItem> oliList = new List<OpportunityLineItem>();
      Map<Id, Id> oppToPricebookMap = new Map<Id, Id>();
      Pricebook2 standardPricebook = [SELECT Id FROM Pricebook2 WHERE IsStandard = true LIMIT 1];
      Map<Id, PricebookEntry> productEntries = new Map<Id, PricebookEntry>(
         [SELECT Id, Product2Id, UnitPrice FROM PricebookEntry WHERE Pricebook2Id = :standardPricebook.Id AND IsActive = true limit 1]
       );
        for (Opportunity opp : oppList) {
        if (opp.Pricebook2Id == null) {
            oppToPricebookMap.put(opp.Id, standardPricebook.Id);
        }
      }
      if(!oppToPricebookMap.isEmpty()) {
        List<Opportunity> oppListToUpdate = new List<Opportunity>();
        for (Id oppId : oppToPricebookMap.keySet()) {
            Opportunity oppToUpdate = new Opportunity(Id = oppId, Pricebook2Id = oppToPricebookMap.get(oppId));
            oppListToUpdate.add(oppToUpdate);
        }
        update oppListToUpdate;
     }
      for(Opportunity opp : oppList) {
         for (PricebookEntry entry : productEntries.values()) {
            OpportunityLineItem oli = new OpportunityLineItem();
            oli.OpportunityId = opp.Id;
            oli.PricebookEntryId = entry.Id;
            oli.Quantity = 1; 
            oli.UnitPrice = entry.UnitPrice; 
            oliList.add(oli);
        }
    }
    if (!oliList.isEmpty()) {
        insert oliList;
    }

    }
    

        public static void mutlipicklistChange(List<Opportunity> oppList)
        {
          Set<Id> accountIds = new Set<Id>();
          Map<Id, String> oppPicklistValues = new Map<Id, String>();
          for(Opportunity opp : oppList) {
          if (opp.AccountId != null) {
            accountIds.add(opp.AccountId);
            oppPicklistValues.put(opp.AccountId, opp.MultipicklistOpportunity__c);
         }
     }
      List<Account> accountsToUpdate = [SELECT Id,MultipicklistAccount__c FROM Account WHERE Id IN :accountIds];
      for (Account acc : accountsToUpdate) {
        if (oppPicklistValues.containsKey(acc.Id)) {
            acc.MultipicklistAccount__c = oppPicklistValues.get(acc.Id);
        }
    }
     if (!accountsToUpdate.isEmpty()) {
        update accountsToUpdate;
      }
    }

    public static void updateOpportunityAmount(List<Opportunity> oppList)
    {
       Set<Id> accIds = new Set<Id>();
       for(Opportunity opp: oppList)
       {
         if(opp.AccountId!= null)
         {
          accIds.add(opp.AccountId);
         }
       }
       List<Account> accountsToUpdate = [SELECT Id, AnnualRevenue FROM Account WHERE Id IN :accIds];
       for (Account acc : accountsToUpdate) {
        Decimal totalOpportunityAmount = 0;
        List<Opportunity> relatedOpportunities = [SELECT Amount FROM Opportunity WHERE AccountId = :acc.Id];
        
        for (Opportunity opp : relatedOpportunities) {
            totalOpportunityAmount += opp.Amount;
        }
        
        acc.AnnualRevenue = totalOpportunityAmount;
      }
      if(!accountsToUpdate.isEmpty())
      {
       update accountsToUpdate;
      }

    }
    public static void statusChangeSendEmailTemplate(List<Opportunity> oppList, Map<Id,Opportunity> oldmap){
      List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
      List<EmailTemplate> templateId = [Select Id from EmailTemplate where DeveloperName ='OpportunityStage'];
      // Set<Id> oppId = new Set<Id>();
      // for(Opportunity opp: oppList)
      // {
      //   oppId.add(opp.OwnerId);
      // }
      System.debug('templateId'+ templateId);
      for(Opportunity opp: oppList){
        if(oldmap!=null && oldmap.get(opp.Id).StageName!=opp.StageName){
              Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
              email.setToAddresses(new String[] {opp.OwnerId});
              email.setTargetObjectId(opp.OwnerId);
              email.setTemplateId(templateId[0].Id);
              //email.setSaveAsActivity(false);
              emails.add(email); 
            }
      }
      if(!emails.isEmpty())
      {
        Messaging.sendEmail(emails);
        System.debug('emails'+emails);
      }
      
    }
  }