@RestResource(urlMapping='/AccountContactApi/*')
global with sharing class AccountContactApi {
    
    global class CustomerInput {
        public String customerName;
        public Boolean isAccount;
    }
    
    @HttpPost
    global static void handleCustomerData() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
        
        CustomerInput input = (CustomerInput) JSON.deserialize(req.requestBody.toString(), CustomerInput.class);
        
        if (input == null || String.isBlank(input.customerName)) {
            res.statusCode = 400;
            res.responseBody = Blob.valueOf('Missing or invalid customerName');
            return;
        }

        if (input.isAccount) {
            Account acc = new Account(Name = input.customerName);
            insert acc;
            res.responseBody = Blob.valueOf('Account created: ' + acc.Id);
        } else {
            Contact con = new Contact(LastName = input.customerName);
            insert con;
            res.responseBody = Blob.valueOf('Contact created: ' + con.Id);
        }
    }
}