public class AccountHandlerApex {
    @AuraEnabled // To access in in LWC
    public static String insertAccount(String accountDataString) { // passing the serialized data
        try {
            System.debug('accountDataString: '+accountDataString);
            if(accountDataString == null || accountDataString == ''){
                return 'No data sent';
            }
            // Converting the string data into wrapper class.
            AccountHandlerApex.AccountData accountData = (AccountHandlerApex.AccountData) JSON.deserialize(accountDataString, AccountHandlerApex.AccountData.class); 
            System.debug('accountData: '+accountData);
            Account acc = new Account();
                acc.Name = accountData.name;
                acc.AccountNumber = accountData.accountNumber;
                acc.BillingStreet = accountData.billingAddress;
                acc.Description = accountData.description;
            upsert acc;
            return 'successfully inserted';
        } catch (Exception e) {
            return e.getTypeName().toString();
        }
    }
    // Wrapper class
    public class AccountData{
        public String name {get; set;}
        public String accountNumber {get; set;}
        public String billingAddress {get; set;}
        public String description {get; set;}
    }
}