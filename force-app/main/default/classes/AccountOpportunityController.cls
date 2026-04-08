/*
 ******************************************************
 * @Name of the Class: AccountOpportunityController.js
 * @description      : Fetching the Account records
 * @Author           : Arun Kumar
 * @Created Date     : 30-01-2025
 ******************************************************
 */

public without sharing class AccountOpportunityController {
        @AuraEnabled
        // Fetching the PaginatedAccount
        public static List<Account> getPaginatedAccounts(Integer pageNumber, Integer pageSize) {
            Integer offset = (pageNumber - 1) * pageSize;
            return [SELECT Id, Name, Industry, Phone FROM Account ORDER BY Name LIMIT :pageSize OFFSET :offset];
        }
    
        @AuraEnabled
        //Fetching the TotalAccount
        public static Integer getTotalAccountsCount() {
            return [SELECT COUNT() FROM Account];
        }
    
}