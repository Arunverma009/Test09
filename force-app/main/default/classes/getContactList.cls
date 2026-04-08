public with sharing class getContactList {
    @AuraEnabled(cacheable=true)
    public static List<Contact> getContact() {
        return [Select Id,FirstName,LastName,Phone,Email from Contact Limit 25];

    }
}