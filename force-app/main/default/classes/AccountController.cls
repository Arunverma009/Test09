public with sharing class AccountController {
    @AuraEnabled(cacheable=true)
    public static Account getAccountRecords(String accountName,String newIndustry) 
    {
            Account acc = [SELECT Id, Name, Industry FROM Account WHERE Name = :accountName LIMIT 1];
            acc.Name = accountName;
            acc.Industry = newIndustry;
            update acc;
            return acc;
            // apex
    }
}
        
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
       
        /* try {
            // Query to fetch account records with required fields
            return [
                SELECT Id,Name, Type, Industry,Rating, LastModifiedDate,Status__c FROM Account ORDER BY Status__c DESC, LastModifiedDate DESC
            ];

        } catch (Exception e) {
            // Log the exception and throw an error message back to the user
            System.debug('Error in getAccountRecords: ' + e.getMessage());
            throw new AuraHandledException('Error fetching account records. Please try again later.');
        }*/