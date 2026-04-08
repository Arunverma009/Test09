@RestResource(urlMapping='/accounts/*')
global with sharing class AccountAPI {
    // GET method - Fetch an Account by Id
    @HttpGet
    global static Account getAccountById() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
 
        // Extract Id from the request
        String accountId = req.requestURI.substringAfter('/accounts/');
 
        if (String.isBlank(accountId)) {
            res.statusCode = 400; // Bad Request
            return null;
        }
 
        try {
            Account acc = [SELECT Id, Name, Industry, Phone FROM Account WHERE Id = :accountId LIMIT 1];
            return acc;
        } catch (Exception e) {
            res.statusCode = 404; // Not Found
            return null;
        }
    }
 
    // POST method - Create a new Account
    @HttpPost
    global static String createAccount(String name, String industry, String phone) {
        RestResponse res = RestContext.response;
 
        if (String.isBlank(name)) {
            res.statusCode = 400; // Bad Request
            return 'Error: Name is required';
        }
 
        try {
            Account acc = new Account(Name = name, Industry = industry, Phone = phone);
            insert acc;
            res.statusCode = 201; // Created
            return 'Account created with Id: ' + acc.Id;
        } catch (Exception e) {
            res.statusCode = 500; // Internal Server Error
            return 'Error: ' + e.getMessage();
        }
    }
 
    // PUT/PATCH method - Update an existing Account
    @HttpPatch
    global static String updateAccount(String id, String name, String industry, String phone) {
        RestResponse res = RestContext.response;
 
        if (String.isBlank(id)) {
            res.statusCode = 400; // Bad Request
            return 'Error: Id is required';
        }
 
        try {
            Account acc = [SELECT Id, Name, Industry, Phone FROM Account WHERE Id = :id LIMIT 1];
 
            if (!String.isBlank(name)) acc.Name = name;
            if (!String.isBlank(industry)) acc.Industry = industry;
            if (!String.isBlank(phone)) acc.Phone = phone;
 
            update acc;
            res.statusCode = 200; // OK
            return 'Account updated successfully';
        } catch (Exception e) {
            res.statusCode = 404; // Not Found
            return 'Error: Account not found';
        }
    }
 
    // DELETE method - Delete an Account
    @HttpDelete
    global static String deleteAccount() {
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.response;
 
        // Extract Id from the request
        String accountId = req.requestURI.substringAfter('/accounts/');
 
        if (String.isBlank(accountId)) {
            res.statusCode = 400; // Bad Request
            return 'Error: Id is required';
        }
 
        try {
            Account acc = [SELECT Id FROM Account WHERE Id = :accountId LIMIT 1];
            delete acc;
            res.statusCode = 204; // No Content
            return 'Account deleted successfully';
        } catch (Exception e) {
            res.statusCode = 404; // Not Found
            return 'Error: Account not found';
        }
    }
}