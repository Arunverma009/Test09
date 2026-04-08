/*
 ******************************************************
 * @Name of the Class: AccountOpportunityController.cls
 * @description      : Test Class Account Opportunity Controller
 * @Author           : Arun Kumar
 * @Created Date     : 27-01-2025
 ******************************************************
 */
@isTest
public  class AccountOpportunityControllerTest {
    /**
     * @testSetup method to create test data before executing test methods.
     * This ensures that each test method has a fresh set of accounts.
     */
    @testSetup
    public static void setupTestData() {
        List<Account> accounts = new List<Account>();
        for (Integer i = 0; i < 10; i++) {
            accounts.add(new Account(
                Name = 'Test Account ' + i,
                Industry = 'Technology',
                Phone = '123-456-789' + i
            ));
        }
        insert accounts; // Insert test accounts into the database
    }
    
    /**
     * Test method for getPaginatedAccounts.
     * It verifies that the method correctly retrieves a subset of accounts.
     */
    @isTest
    public static void testGetPaginatedAccounts() {
        Test.startTest();
        List<Account> accounts = AccountOpportunityController.getPaginatedAccounts(1, 5);
        Test.stopTest();

        // Verify that the list is not null and contains exactly 5 accounts
        System.assertNotEquals(null, accounts, 'Accounts list should not be null');
        System.assertEquals(5, accounts.size(), 'Should return 5 accounts');
    }

    /**
     * Test method for getTotalAccountsCount.
     * It ensures that the method correctly returns the total number of accounts.
     */
    @isTest
    public static void testGetTotalAccountsCount() { 
        Test.startTest();
        Integer totalCount = AccountOpportunityController.getTotalAccountsCount();
        Test.stopTest();

        // Verify that the total count matches the number of inserted test accounts
        System.assertEquals(10, totalCount, 'Total count should match the inserted records');
    }
}