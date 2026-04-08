public  class ContactHandler {
    public static void sendEmailOnCreationOfContact (List<Contact> conList){
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(Contact con: conList) 
        {
            Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
            email.setToAddresses(new String[] {con.Email});
            email.setSubject('Regarding the Salesforce Development');
            email.setPlainTextBody('Dear ' + con.LastName + '\n Hope you are doing well.\nThis is to inform you learn new things in salesforce like trigger,apex,etc');
            emails.add(email);
        }
        if(!emails.isEmpty())
        {
         Messaging.sendEmail(emails);
        }

    }
    public static void sendEmailTemplate(List<Contact> conList)
    {
        EmailTemplate template = [Select Id, DeveloperName from EmailTemplate where DeveloperName ='Contact_Email' LIMIT 1];
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for(Contact con: conList){
            if(con.Email!=null)
            {
                Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
                email.setToAddresses(new String[] {con.Email});
                email.setTargetObjectId(con.Id);
                email.setTemplateId(template.Id);
                emails.add(email);
            }
        }
        if(!emails.isEmpty())
        {
            Messaging.sendEmail(emails);
        }
    }
    public static void preventDuplicate(List<Contact> conList)
    { 
        Set<String> emailSet = new Set<String>();
        for (Contact con : conList) {
            if (con.Email != null) {
                emailSet.add(con.Email);
            }
        }
        
        Map<String, Contact> existingContactsMap = new Map<String, Contact>();
        
            for (Contact existingCon : [SELECT Id, Email FROM Contact WHERE Email IN :emailSet]) {
                existingContactsMap.put(existingCon.Email, existingCon);
            }
        
        for (Contact con : conList) {
            if (con.Email != null && existingContactsMap.containsKey(con.Email)) {
                con.addError('A contact with this email already exists.');
            }
        }
    }       

    public static void preventDuplicateEmailandPhone(List<Contact> conList)
    { 
        Set<String> emailSet = new Set<String>();
        Set<String> phoneSet = new Set<String>();
        for (Contact con : conList) {
            if (con.Email != null && con.phone!=null) {
                emailSet.add(con.Email);
                phoneSet.add(con.Phone);
            }
        }
        
        Map<String, Contact> existingContactsMap = new Map<String, Contact>();
         for (Contact existingCon : [SELECT Id, Email ,Phone FROM Contact WHERE Email IN :emailSet and Phone IN:phoneSet]) {
            existingContactsMap.put(existingCon.Email, existingCon);
            existingContactsMap.put(existingCon.phone, existingCon);
            }
        
        for (Contact con : conList) {
            if (con.Email != null && existingContactsMap.containsKey(con.Email) && con.phone != null && existingContactsMap.containsKey(con.phone)) {
                con.addError('A contact with this  & phone already exists.');
                //con.addError('A contact with this phone already exists.');
            }
            if (con.Email != null && !existingContactsMap.containsKey(con.Email) && con.phone != null && existingContactsMap.containsKey(con.phone)) {
                //con.addError('A contact with this  & phone already exists.');
                con.addError('A contact with this phone already exists.');
            }
            if (con.Email != null && existingContactsMap.containsKey(con.Email) && con.phone != null && !existingContactsMap.containsKey(con.phone)) {
                //con.addError('A contact with this  & phone already exists.');
                con.addError('A contact with this email already exists.');
            }

        }
    }   
    
    public static void contactUpdatePopOnAccount(List<Contact> conList)
    {
        Set<Id> accIds = new Set<Id>();
        for(Contact con: conList)
        {
            if(con.AccountId!=null)
            {
                accIds.add(con.AccountId);
            }
             
        }
        Map<Id, Decimal> accountTotalOpportunityMap = new Map<Id, Decimal>();
        for (Opportunity opp : [SELECT AccountId, Amount FROM Opportunity WHERE AccountId IN :accIds]) {
            if (!accountTotalOpportunityMap.containsKey(opp.AccountId)) {
                accountTotalOpportunityMap.put(opp.AccountId, 0);
            }
            accountTotalOpportunityMap.put(opp.AccountId, accountTotalOpportunityMap.get(opp.AccountId) + opp.Amount);
        }
        List<Account> accountsToUpdate = new List<Account>();

        for (Id accountId : accountTotalOpportunityMap.keySet()) {
        Account acc = new Account(
            Id = accountId,
            TotalOpportunityAmount__c = accountTotalOpportunityMap.get(accountId)
        );
        accountsToUpdate.add(acc);
        }
        if (!accountsToUpdate.isEmpty()) {
            update accountsToUpdate;
            System.debug('accountsToUpdate'+accountsToUpdate);
        }
    }
}