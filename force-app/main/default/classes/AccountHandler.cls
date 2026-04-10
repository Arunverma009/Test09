public class AccountHandler {
    /*public static void creatAssociatedContact(List<Account> accList) {
    List<Contact> conList = new List<Contact>();
     if(!accList.isEmpty())
     {  
        for(Account acc: accList)
        {
          Contact con = new Contact();
          con.LastName = acc.Name;
          con.AccountId = acc.Id;
          conList.add(con);
        }

     }

     if(!conList.isEmpty())
     {
        insert conList;
     }

    }*/

    public static void createRelatedContact(List<Account> accList)
    {
      List<Contact> conList = new List<Contact>();
      for(Account acc: accList)
      {
         Contact con = new Contact();
         con.LastName = acc.Name;
         con.Phone = acc.Phone;
         con.AccountId = acc.Id;
         conList.add(con);
      }
    
    if(!conList.isEmpty())
    {
      insert conList; 
    }
   }

    public static void createRelatedContactToAccount(List<Account> accList){ 
        List<Contact> conList = new List<Contact>();
            for(Account acc: accList)
            {
               if(acc.Industry == 'Banking')
               {
                 Contact con = new Contact();
                 con.LastName = acc.Name;
                 con.Phone = acc.Phone;
                 con.AccountId = acc.Id;
                 conList.add(con);
               }
            }
        
        if(!conList.isEmpty()) 
        {
          insert conList;
        }
       
    }

    public static void createRelatedOpportunity(list<Account> accList)
    {
      list<Opportunity> oppList = new List<Opportunity>();
      for(Account acc: accList)
      {
         Opportunity opp = new Opportunity();
         opp.Name = acc.Name;
         opp.StageName = 'Closed Lost';
         opp.CloseDate = System.today();
         opp.AccountId = acc.Id;
         oppList.add(opp);
      }
      if(!opplist.isEmpty())
      {
         insert oppList;
      }
    }

    public static void createRelatedContandOpp(List<Account> accList)
    {
      List<Contact> conList = new List<Contact>();
      List<Opportunity> oppList = new List<Opportunity>();
      if(!accList.isEmpty())
      {
         for(Account acc: accList)
         {
            if(acc.Contact__c == true)
            {
               Contact con = new Contact();
               con.LastName = acc.Name;
               con.AccountId = acc.Id;
               conList.add(con);
            }
            if(acc.Opportunity__c == true && acc.Active__c == 'Yes')
            {
             Opportunity opp = new Opportunity();
             opp.Name = acc.Name;
             opp.CloseDate = System.today();
             opp.StageName = 'Closed Won';
             opp.AccountId = acc.Id;
             oppList.add(opp);
            }
         }
      }
      if(!conList.isEmpty())
      {
         insert ConList;
      } 
      if(!oppList.isEmpty())
      {
         insert oppList;
      }   

    }
   
     public static void shareRecordToStandardUser(List <Account> accList)
     {
       List<AccountShare> accountShares = new List<AccountShare>();
       List<profile> standardUserprofile =[Select Id from Profile where Name ='Standard User'LIMIT 1];
       List<User>standardUser = [SELECT Id FROM User WHERE ProfileId = :standardUserProfile[0].Id LIMIT 1];
       for(Account acc: accList)
       {
         Accountshare accShare = new Accountshare();
         accShare.AccountId = acc.Id;
         accShare.UserorGroupId = standardUser[0].Id;
         System.debug('acc'+accShare.UserorGroupId);
         accshare.AccountAccessLevel ='';
         accshare.OpportunityAccessLevel ='Read';
         //accShare.ContactAccessLevel='Edit';
         accShare.CaseAccessLevel='Read';
         accountShares.add(accshare);
       }
       if(!accountShares.isEmpty())
       {
         insert accountShares;
       }
     }

    public static void updatePhoneOnRelContact(List <Account> accList, Map<Id,Account> accOldMap)
    {
      List<Contact> conList = new List<Contact>();
      Set<Id> accIds = new Set<Id>();
      for(Account acc: accList)
      {
         if(accOldMap!= null && accOldMap.get(acc.Id).Phone!= acc.Phone)
         {
            accIds.add(acc.Id);
         }

      }
      for(Account acc:[Select Id,Phone ,(Select Id,HomePhone from Contacts) from Account where Id IN: accIds])
      {
         if(acc.Contacts!=null)
         {
            for(Contact con: acc.Contacts)
            {
               con.HomePhone = acc.Phone;
               conList.add(con);
            }
         }
      }
      if(!conList.isEmpty())
      {
        update conList;
      }
    }

    public static void updateMailingAddressRelContact(List<Account> accList,Map<Id,Account> accOldMap)
    {
      
       Set<Id> accIds = new Set<Id>();// Using set to store the values
       Map<Id,Account> accMap = new Map<Id,Account>();
       for(Account acc: accList)
       {
         if(accOldMap!=null && accOldMap.get(acc.Id).BillingAddress!= acc.BillingAddress)
         {
           //accIds.add(acc.Id); // Storing the account Id in Set.
           accMap.put(acc.Id,acc);
         }
       }

       List<Contact> conList = new List<Contact>();
       /*for(Account acc: [Select Id,BillingAddress,(Select Id,MailingAddress from Contacts) from Account where Id IN: accIds])
       {
         if(acc.Contacts!=null)
         {
            for(Contact con: acc.Contacts)
            {
               con.MailingCity = acc.BillingCity;
               con.MailingCountry = acc.BillingCountry;
               con.MailingState = acc.BillingState;
               con.MailingStreet = acc.BillingStreet;
               con.MailingPostalCode = acc.BillingPostalCode;
               conList.add(con);
            }
         }
       }*/
      for(Contact con:[Select Id,MailingAddress,AccountId from Contact where AccountId IN : accMap.KeySet()])
      {
        if(accMap.containsKey(con.AccountId))
        {
               con.MailingCity = accOldMap.get(con.AccountId).BillingCity;
               con.MailingCountry = accOldMap.get(con.AccountId).BillingCountry;
               con.MailingState = accOldMap.get(con.AccountId).BillingState;
               con.MailingStreet = accOldMap.get(con.AccountId).BillingStreet;
               con.MailingPostalCode = accOldMap.get(con.AccountId).BillingPostalCode;
               conList.add(con);
          
        }
      }
       if(!conList.isEmpty())
       {
         update conList;
       }
    }
   
   public static void updateAllOppStage(List<Account> newList, Map<Id,Account> oldmap)
   {
      List<Opportunity> oppList = new List<Opportunity>();
      Map<Id,Account> newmap = new Map<Id,Account>();
      for(Account acc: newList)
      {
        // if(Oldmap.get(acc.Id).Active__c!=acc.Active__c)
        if(Oldmap.get(acc.Id).Active__c == 'Yes' && acc.Active__c == 'No')
         {
            newmap.put(acc.Id,acc);
         }
      }
      for(Opportunity opp:[Select AccountId from Opportunity where AccountId IN: newmap.keySet() and StageName!='Closed Won'])
      {
         opp.StageName = 'Closed Lost';
         oppList.add(opp);
      }
      if(!oppList.isEmpty())
      {
         update oppList;
      }

       
   }
   


    public static void numberOfContacts(List<Account> accList)
    {
       List<Contact> conList = new List<Contact>();
       if(!accList.isEmpty())
       {
        for(Account acc:accList)
        {
            if(acc.NumberofLocations__c!=Null)
            {
                // for(Integer i=1; i<= Integer.valueOf(acc.NumberofLocations__c);i++) 
                for(Integer i=1; i<= (Integer)acc.NumberofLocations__c;i++) 
                {
                    Contact con = new Contact();
                    con.LastName = acc.Name+i;
                    con.Phone = acc.Phone;
                    con.AccountId = acc.Id;
                    conList.add(con);
                }

            }
            
        }
       if(!conList.isEmpty())
       {
        insert conList;
       }
          
    }

         
   }
       
    public static void updateField(List<Account> accList)
    {
       if(!accList.isEmpty())
       {
         for(Account acc: accList)
         {
            if(acc.Industry!=null && acc.Industry=='Media')
            {
              acc.Rating = 'Hot';
            }
         }
       }  
    }

    public static void copyBillingToShippingAddress(List<Account> newList)
    {
     
          for(Account acc: newList)
          { 
            if(acc.CopyBillingToShipping__c == true)
            {
               acc.ShippingStreet = acc.BillingStreet;
               acc.ShippingCity = acc.BillingCity;
               acc.ShippingPostalCode = acc.BillingPostalCode;
               acc.ShippingState= acc.BillingState;
               acc.ShippingCountry = acc.BillingCountry;
            }
            
          }
      }

      public static void updatePhoneInDescription(List<Account> accList,Map<Id,Account> oldMap)
      {
         for(Account acc: accList)
         {
            if(oldMap!= null && oldMap.get(acc.Id).Phone!=acc.Phone)
            {
               acc.Description = 'Phone is Updated '+' Old Value :' + oldMap.get(acc.Id).phone + ' && ' + ' New Value : ' +acc.phone;
            }
         }
      }

      public static void updatePhone(List<Account> accList, Map<Id,Account> oldmap)
      {
         for(Account acc: accList)
         {
            if(oldMap!=null && oldMap.get(acc.Id).Phone!=acc.Phone)
            {
             acc.Description ='Phone is Updated'+acc.phone;
            }
         }
         
      } 
      public static void preventDeletionOfActiveAccount(List<Account> accList)
      {
        for(Account acc: accList)
        {
          if(acc.Active__c == 'Yes')
          {
            //acc.addError('Active account cann\'t be deleted');
              acc.addError(label.Show_error);
          }
        }
      }

      public static void preventDelofAccountCreatedDate(List<Account> accList)
      {
         for(Account acc: accList)
         {
            
            if(acc.CreatedDate < System.today()-2)
            {
              acc.addError(label.CreatedDate); 
            }
         }
         
      }

     public static void preventDelofAccountOnlySystemAdmin(List<Account> accList)
     {

      profile p = [Select Id, name from Profile where name='System Administrator' LIMIT 1];
      if(p.Id!= UserInfo.getProfileId())
      {
         for(Account acc: accList)
         {
           acc.addError('Only System Admin can delete the account');
         }
      }
       
     }
     public static void preventDelIfRelOpportunity(List<Account> accList)
    {
      Set<Id> accountIds = new Set<Id>();
      for (Account acc : accList) 
      {
        accountIds.add(acc.Id);
      }
      Set<Id> accountsWithOpportunities = new Set<Id>();
      for(Opportunity opp : [SELECT AccountId FROM Opportunity WHERE AccountId IN :accountIds]) 
      {
        accountsWithOpportunities.add(opp.AccountId);
     }
       for(Account acc : accList) {
      if (accountsWithOpportunities.contains(acc.Id)) 
      {
         acc.addError(Label.RelatedOpp);
      }
      }
   }
   public static void preventDelIfRelatedCase(List<Account> accList)
    {
        Set<Id> accountIds = new Set<Id>();
        for(Account acc: accList)
        {
            accountIds.add(acc.Id);
        }
        Set<Id> accountsWithCase = new Set<Id>();
        for(Case c: [Select AccountId FROM Case WHERE AccountId IN: accountIds])
        { 
            accountsWithCase.add(c.AccountId);
        }
        for(Account acc: accList)
        {
            if(accountsWithCase.contains(acc.Id))
            {
                acc.addError(Label.RelatedCase);
            }
        }
    }
    public static void changeAccountOwner(List<Account> accList,Map<Id,Account> oldMap )
    {
      List<Contact> conList = new List<Contact>();
      Map<Id,Account> accMap = new Map<Id,Account>();
      for(Account acc: accList)
      {
        if(Oldmap.get(acc.Id).OwnerId!= acc.OwnerId)
        {
         accMap.put(acc.Id,acc);
        }
         
      }
      for(Contact con:[Select AccountId from Contact where AccountId IN:accMap.keySet()])
      {
         con.OwnerId = accMap.get(con.AccountId).OwnerId;
         conList.add(con);
      }
      if(!conList.isEmpty())
     {
       update conList;
     }

    }
     public static void changeAccountTypeSendEmail(List<Account> accList,Map<Id,Account> oldMap)
     {
      Set<Id> accIds = new Set<Id>();
      for(Account acc: accList)
      {
        if(acc.Type!=oldMap.get(acc.Id).Type)
        {
         accIds.add(acc.Id); 
        }
      }
      List<Contact> conList =[Select Email,AccountId from Contact where AccountId IN: accIds];
      List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
      for(Contact con: conList)
      {
        if(con.Email!=null)
        {

         Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
         email.setToAddresses(new String[] {con.Email});
         email.setSubject('Account Update Info');
         email.setPlainTextBody('Your account information has been updated successfully. Account Name: ');
         emails.add(email);
        }
      }
      if(!emails.isEmpty())
      {
         Messaging.sendEmail(emails);
      }

     }
     public static void restrictAccount(Map<Id, Account> newAccount, Map<Id, Account> oldAccount) {
    
    if (newAccount != null && oldAccount != null) {
        
        for (Account acc : newAccount.values()) {
            
            Account oldRecords = oldAccount.get(acc.Id); // moved outside
            
            if (oldRecords != null && 
                oldRecords.LastModifiedDate.addHours(1) > System.now()) {
                
                acc.addError('You cannot update account within 1 hour of last update');
            }
        }    
        
    }
   
}

public static void presentActiveCheck(Map<Id,Account> newMap,Map<Id,Account> oldMap){
   for(Account acc : newMap.values()){
       Account oldAcc = oldMap.get(acc.Id);
       if(oldAcc.Active__c =='Yes' && acc.Active__c!='Yes')
       {
        acc.addError('Account cannot be deactivted once active');
       }  
   }
  
 }   
}