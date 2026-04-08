/*
 ******************************************************
 * @Name of the Class: AccountNamedChanged.cls
 * @description      : Whenever changing the Standard Account name the checking the checkbox named_Change
 * @Author           : Arun Kumar
 * @Created Date     : 04-02-2025
 ******************************************************
 */

public with sharing class AccountNameChanged {
    public static void NamedChanged (List<Account> accList,Map<Id,Account> oldMap){
        for(Account acc: accList){
                if(acc.Name!=oldMap.get(acc.Id).Name){
                    acc.Name_Changed__c = true;
                }
        }

    }

    
}