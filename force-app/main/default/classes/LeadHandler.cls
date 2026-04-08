public class LeadHandler {
    public static void fieldUpdate(list <Lead> newList)
    {
        for(Lead l: newList)
        {
           if(l.LeadSource == 'Web')
           {
              l.Rating='Hot';
           }
           else if(L.LeadSource!=Null)
           {
              l.Rating='Cold';
           } 
         
        }
    }
    public static void sendPdf(List<Lead> newList)
    {
      Document doc =[Select Id, Name,Body from Document Where Name ='Trigger' LIMIT 1];
      List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
      for(Lead l: newList)
      {
         Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
         email.setToAddresses(new string[]{l.Email} );
         email.setSubject('Welcome');
         email.setPlainTextBody('Please find the attached Pdf');
         

        Messaging.EmailFileAttachment attachment = new Messaging.EmailFileAttachment();
        attachment.setFileName(doc.Name);
        attachment.setBody(doc.Body);
        email.setFileAttachments(new Messaging.EmailFileAttachment[] { attachment });
        emails.add(email);
      }
      if(!emails.isEmpty())
      {
       Messaging.sendEmail(emails);
      }  

    }

    public static void convertLeadToAccConOpp(List<Lead> newList)
    {
         List<Account> accountsToInsert = new List<Account>();
         List<Contact> contactsToInsert = new List<Contact>();
         List<Opportunity> opportunitiesToInsert = new List<Opportunity>();
         
     
         for(Lead lead : newList) {
             
             Account newAccount = new Account(
                 Name = lead.Company,
                 BillingStreet = lead.Street,
                 BillingCity = lead.City,
                 BillingState = lead.State,
                 BillingPostalCode = lead.PostalCode,
                 BillingCountry = lead.Country
             );
             
             accountsToInsert.add(newAccount);
     
             Contact newContact = new Contact(
                 FirstName = lead.FirstName,
                 LastName = lead.LastName,
                 Email = lead.Email,
                 Phone = lead.Phone,
                 AccountId = null
             );
   
             contactsToInsert.add(newContact);
     
    
             Opportunity newOpportunity = new Opportunity(
                 Name = lead.Company,
                 CloseDate = System.today().addMonths(1),
                 StageName = 'Prospecting', 
                 AccountId = null 
             );
     
             opportunitiesToInsert.add(newOpportunity);
         }
         insert accountsToInsert;
   
         for (Integer i = 0; i < Trigger.new.size(); i++) {
        
             Account insertedAccount = accountsToInsert[i];

             contactsToInsert[i].AccountId = insertedAccount.Id;
   
             opportunitiesToInsert[i].AccountId = insertedAccount.Id;
         }
   
         insert contactsToInsert;
         insert opportunitiesToInsert;
     }

}