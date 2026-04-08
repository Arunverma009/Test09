@isTest
public class AccountNameChangedTest {
    @testSetup
    static void setup() {
        // Create a test account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;
    }

    @isTest
    static void testNameChange() {
        // Retrieve the test account
        Account testAccount = [SELECT Id, Name FROM Account WHERE Name = 'Test Account' LIMIT 1];

        // Update the account name
        testAccount.Name = 'Updated Test Account';
        update testAccount;

        // Retrieve the updated account
        Account updatedAccount = [SELECT Name, Name_Changed__c FROM Account WHERE Id = :testAccount.Id];

        // Verify that the Name_Changed__c field is set to true
        System.assertEquals(true, updatedAccount.Name_Changed__c);
    }

    @isTest
    static void testNameNoChange() {
        // Retrieve the test account
        Account testAccount = [SELECT Id, Name FROM Account WHERE Name = 'Test Account' LIMIT 1];

        // Update the account without changing the name
        update testAccount;

        // Retrieve the updated account
        Account updatedAccount = [SELECT Name, Name_Changed__c FROM Account WHERE Id = :testAccount.Id];

        // Verify that the Name_Changed__c field is still false
        System.assertEquals(false, updatedAccount.Name_Changed__c);
    }
}