/*
 ******************************************************
 * @Name of the Class: ContactDuplicateChecker.cls
 * @description      : Checking the dupliaction of email of Contact
 * @Author           : Arun Kumar
 * @Created Date     : 10-02-2025
 ******************************************************
 */

public class ContactDuplicateChecker {
    public static void validateUniqueEmails(List<Contact> newContacts) {
        Set<String> newEmails = new Set<String>();

        for (Contact con : newContacts) {
            if (con.Email != null) {
                newEmails.add(con.Email);
            }
        }

        // Query existing Contacts with these emails
        Map<String, Contact> existingContacts = new Map<String, Contact>();
        for (Contact con : [SELECT Id, Email FROM Contact WHERE Email IN :newEmails]) {
            existingContacts.put(con.Email, con);
        }
        for (Contact con : newContacts) {
            if (con.Email!= null  && existingContacts.containsKey(con.Email)) {
                con.addError('A Contact with this Email already exists.');
            }
        }
    }
}