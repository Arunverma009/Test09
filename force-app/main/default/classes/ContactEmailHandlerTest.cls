/*
 ******************************************************
 * @Name of the Class: ContactEmailHandlerTest.cls
 * @description      : On change of email of send the email to contact
 * @Author           : Arun Kumar
 * @Created Date     : 10-02-2025
 ******************************************************
 */

@isTest
public class ContactEmailHandlerTest {
    
    @testSetup
    static void setupTestData() {
        Contact testContact = new Contact(FirstName = 'John', LastName = 'Doe', Email = 'john.doe@example.com');
        insert testContact;
    }
    
    @isTest
    static void testEmailChangeTrigger() {
        // Retrieve the test contact
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];

        // Update the email to trigger the logic
        testContact.Email = 'new.email@example.com';
        
        Test.startTest();
        update testContact;
        Test.stopTest();
        
        // Verify that the email has been updated
        Contact updatedContact = [SELECT Id, Email FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals('new.email@example.com', updatedContact.Email);
    }
    
    @isTest
    static void testEmailNotChanged() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];

        Test.startTest();
        update testContact; // No email change
        Test.stopTest();

        // Since email didn't change, the trigger should NOT have called sendEmail
        System.assertEquals(0, Limits.getEmailInvocations());
    }

    @isTest
    static void testNullEmailUpdate() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];
        testContact.Email = null; // Set email to null

        Test.startTest();
        update testContact;
        Test.stopTest();

        // Ensure email is set to null
        Contact updatedContact = [SELECT Id, Email FROM Contact WHERE Id = :testContact.Id];
        System.assertEquals(null, updatedContact.Email);
    }

    @isTest
    static void testDirectHandlerMethod() {
        Contact testContact = [SELECT Id, Email FROM Contact LIMIT 1];
        testContact.Email = 'another.email@example.com';

        Test.startTest();
        ContactEmailHandler.emailChange(new List<Contact>{testContact}, new Map<Id, Contact>{ testContact.Id => testContact });
        Test.stopTest();
    }
}