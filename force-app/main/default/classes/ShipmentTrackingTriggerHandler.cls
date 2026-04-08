public class ShipmentTrackingTriggerHandler {
    
    public static void afterInsert(List<Shipment_Tracking__c> newList) {
        Set<Id> shipmentTrackingIds = new Set<Id>();
        for (Shipment_Tracking__c record : newList) {
            shipmentTrackingIds.add(record.Id);
        }
        sendShipmentTrackingEmails(shipmentTrackingIds);
    }
    
    public static void sendShipmentTrackingEmails(Set<Id> shipmentTrackingIds) {
        
        List<EmailTemplate> templates = [
            SELECT Id 
            FROM EmailTemplate 
            WHERE DeveloperName =: System.Label.ShipmentTrackingCraeteEmail
            LIMIT 1
        ];
        
        if (templates.isEmpty()) {
            return;
        }
        
        Map<Id, Shipment_Tracking__c> recordsMap = new Map<Id, Shipment_Tracking__c>([
            SELECT Id, Name, CreatedById,
                   Sales_Order__c,
                   Sales_Order__r.varcpq__Client__c,
                   Sales_Order__r.Automated_Shipping_Notification_Emails__c,
                   Purchase_Order__c,
                   Purchase_Order__r.varcpq__Sales_Order__c,
                   Purchase_Order__r.varcpq__Sales_Order__r.varcpq__Client__c,
                   Purchase_Order__r.varcpq__Sales_Order__r.Automated_Shipping_Notification_Emails__c,
                   Asset__c,
                   Asset__r.varcpq__Sales_Order__c,
                   Asset__r.varcpq__Sales_Order__r.varcpq__Client__c,
                   Asset__r.varcpq__Sales_Order__r.Automated_Shipping_Notification_Emails__c,
                   Asset__r.Parent.varcpq__Sales_Order__c,
                   Asset__r.Parent.varcpq__Sales_Order__r.varcpq__Client__c,
                   Asset__r.Parent.varcpq__Sales_Order__r.Automated_Shipping_Notification_Emails__c
            FROM Shipment_Tracking__c
            WHERE Id IN :shipmentTrackingIds
        ]);
        
        Set<Id> accountIds = new Set<Id>();
        Map<Id, Id> shipmentToAccountMap = new Map<Id, Id>();
        Map<Id, String> shipmentToManualEmailsMap = new Map<Id, String>();
        
        for (Shipment_Tracking__c record : recordsMap.values()) {
            Id accountId = null;
            String manualEmails = null;
            
            if (record.Sales_Order__c != null) {
                accountId = record.Sales_Order__r.varcpq__Client__c;
                manualEmails = record.Sales_Order__r.Automated_Shipping_Notification_Emails__c;
            } else if (record.Purchase_Order__c != null && record.Purchase_Order__r.varcpq__Sales_Order__c != null) {
                accountId = record.Purchase_Order__r.varcpq__Sales_Order__r.varcpq__Client__c;
                manualEmails = record.Purchase_Order__r.varcpq__Sales_Order__r.Automated_Shipping_Notification_Emails__c;
            } 
            
            if (accountId != null) {
                accountIds.add(accountId);
                shipmentToAccountMap.put(record.Id, accountId);
            }
            
            if (String.isNotBlank(manualEmails)) {
                shipmentToManualEmailsMap.put(record.Id, manualEmails);
            }
        }
        
        Map<Id, List<Contact>> accountToContactsMap = getASNSubscribedContacts(accountIds);
        
        List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        
        for (Shipment_Tracking__c record : recordsMap.values()) {
            Set<String> emailAddresses = new Set<String>();
            Contact targetContact = null;
            
            Id accountId = shipmentToAccountMap.get(record.Id);
            if (accountId != null && accountToContactsMap.containsKey(accountId)) {
                List<Contact> contacts = accountToContactsMap.get(accountId);
                for (Contact con : contacts) {
                    emailAddresses.add(con.Email.toLowerCase());
                }
                if (!contacts.isEmpty()) {
                    targetContact = contacts[0];
                }
            }
            
            String manualEmails = shipmentToManualEmailsMap.get(record.Id);
            emailAddresses.addAll(parseEmails(manualEmails));
            
            if (!emailAddresses.isEmpty()) {
                Messaging.SingleEmailMessage email = createEmailMessage(
                    emailAddresses,
                    templates[0].Id,
                    record.Id,
                    targetContact,
                    record.CreatedById
                );
                emails.add(email);
            }
        }
        
        sendEmails(emails);
    }
    
    private static Map<Id, List<Contact>> getASNSubscribedContacts(Set<Id> accountIds) {
        Map<Id, List<Contact>> accountToContactsMap = new Map<Id, List<Contact>>();
        
        if (accountIds.isEmpty()) {
            return accountToContactsMap;
        }
        
        for (Contact con : [
            SELECT Id, Email, AccountId, Name
            FROM Contact
            WHERE AccountId IN :accountIds
              AND Active__c = true
              AND Subscribed_to_ASN__c = true
              AND Email != null
        ]) {
            if (!accountToContactsMap.containsKey(con.AccountId)) {
                accountToContactsMap.put(con.AccountId, new List<Contact>());
            }
            accountToContactsMap.get(con.AccountId).add(con);
        }
        
        return accountToContactsMap;
    }
    
    private static Set<String> parseEmails(String emailString) {
        Set<String> emails = new Set<String>();
        
        if (String.isBlank(emailString)) {
            return emails;
        }
        
        for (String em : emailString.split(',')) {
            String trimmedEmail = em.trim().toLowerCase();
            if (String.isNotBlank(trimmedEmail)) {
                emails.add(trimmedEmail);
            }
        }
        
        return emails;
    }
    
    private static Messaging.SingleEmailMessage createEmailMessage(
        Set<String> toAddresses,
        Id templateId,
        Id whatId,
        Contact targetContact,
        Id createdById
    ) {
        Messaging.SingleEmailMessage email = new Messaging.SingleEmailMessage();
        email.setToAddresses(new List<String>(toAddresses));
        email.setTemplateId(templateId);
        email.setWhatId(whatId);
        email.setSaveAsActivity(false);
        
        if (targetContact != null) {
            email.setTargetObjectId(targetContact.Id);
        } else {
            email.setTargetObjectId(createdById);
            email.setTreatTargetObjectAsRecipient(false);
        }
        
        return email;
    }
    
    private static void sendEmails(List<Messaging.SingleEmailMessage> emails) {
        if (emails.isEmpty()) {
            return;
        }
        
        Messaging.sendEmail(emails, false);
    }
}