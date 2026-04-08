@isTest
private class AccountHandlerApexTest {
    
    @TestSetup
    static void makeData(){
        Account acc = new Account();
                acc.Name = 'TestAccount';
                acc.AccountNumber ='12345' ;
                acc.BillingStreet ='Testclass';
                acc.Description ='Kukatpally';
            insert acc;
    }

    @isTest
    static void testInsertAccountSuccess() {
        AccountHandlerApex.AccountData accountData = new AccountHandlerApex.AccountData();
        accountData.accountNumber = '12234';
        accountData.name ='Test';
        accountData.description='Testclass';
        accountData.billingAddress='Kukatpally';
        try {
            String result =  AccountHandlerApex.insertAccount(JSON.serialize(accountData));
            Assert.areEqual('successfully inserted', result);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }
    @isTest
    static void testInsertAccountFailedMissingParameter() {
        AccountHandlerApex.AccountData accountData = new AccountHandlerApex.AccountData();
        accountData.accountNumber = '12121';
        accountData.name ='';
        accountData.description='Testclass';
        accountData.billingAddress='Kukatpally';
        try {
            String result =  AccountHandlerApex.insertAccount(JSON.serialize(accountData));
            Assert.areEqual('System.DmlException', result);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }
    @isTest
    static void testInsertAccountFailedNoDataSent() {
        try {
            String result =  AccountHandlerApex.insertAccount('');
            Assert.areEqual('No data sent', result);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }
    @isTest
    static void testInsertAccountUpdateSuccess() {
        AccountHandlerApex.AccountData accountData = new AccountHandlerApex.AccountData();
        accountData.accountNumber = '09876';
        accountData.name ='TestAccount';
        accountData.description='Testclass';
        accountData.billingAddress='Kukatpally';
        try {
            String result =  AccountHandlerApex.insertAccount(JSON.serialize(accountData));
            Assert.areEqual('successfully inserted', result);
            List<Account> accList =[Select Name from Account where Name ='TestAccount' LIMIT 1];
            String accNumber = accList[0].AccountNumber;
            Assert.areEqual('09876', accNumber);
        } catch (Exception e) {
            System.debug(e.getMessage());
        }
    }
}