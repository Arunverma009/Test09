public with sharing class SearchContacts {
    @AuraEnabled(cacheable=true)
    public static List<Contact> findContacts(string searchtext) {
        string key = '%'+searchtext+'%';
        return[Select Id,FirstName,LastName,Phone from Contact where FirstName like :key];
    }
    
}