public with sharing class AccountFetch 
{
    @AuraEnabled(cacheable = true)
    public static List<Account> AccountFetchRecords() {
        return [Select Id,Name,Phone,Rating,Type from Account LIMIT 25];

    }
    @AuraEnabled
    public static void updateAccounts(List<Account> accountList) {
        update accountList;
    }
}