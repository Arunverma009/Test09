/*
 ******************************************************
 * @Name of the Class: ContactEmailHandler.cls
 * @description      : On change of email of send the email to contact
 * @Author           : Arun Kumar
 * @Created Date     : 10-02-2025
 ******************************************************
 */


public class ContactEmailHandler{
    public static void emailChange(List<Contact> newContacts,Map<Id,Contact> oldContacts) {
        Map<Id, String> updatedEmails = new Map<Id, String>();
        for (Contact newCon : newContacts) {
            Contact oldCon = oldContacts.get(newCon.Id);
            if (newCon.Email != oldCon.Email && newCon.Email != null) {
                updatedEmails.put(newCon.Id, newCon.Email);
            }
        }
        if (!updatedEmails.isEmpty()) {
            sendEmail(updatedEmails);
        }
    }
    @future(callout=false)
    public static void sendEmail(Map<Id, String> contactEmails) {
         List<Messaging.SingleEmailMessage> emails = new List<Messaging.SingleEmailMessage>();
        for (String newEmail : contactEmails.values()) {
            Messaging.SingleEmailMessage mail = new Messaging.SingleEmailMessage();
            mail.setToAddresses(new List<String>{newEmail});
            mail.setSubject('Your Email has been Updated');
            mail.setPlainTextBody('Hello,\n\nYour email has been successfully updated.\n\nBest Regards,\nYour Company Name');
            emails.add(mail);
        }
        if (!emails.isEmpty()) {
            Messaging.sendEmail(emails);
        }
    }
}