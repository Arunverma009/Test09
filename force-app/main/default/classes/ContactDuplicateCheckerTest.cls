/*
 ******************************************************
 * @Name of the Class: ContactDuplicateCheckerTest.cls
 * @description      : Checking the dupliaction of email of Contact
 * @Author           : Arun Kumar
 * @Created Date     : 10-02-2025
 ******************************************************
 */


@isTest
public class ContactDuplicateCheckerTest {
    
    // Test Setup Method - Runs once and creates test data for all test methods
    @testSetup
    static void setupTestData() {
        Contact contact1 = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com'
        );
        insert contact1;
    }

    @isTest
    static void testPreventDuplicateContacts() {
        // Attempt to insert a duplicate Contact
        Contact duplicateContact = new Contact(
            FirstName = 'Jane',
            LastName = 'Doe',
            Email = 'john.doe@example.com' // Same email as existing contact1
        );

        Test.startTest();
        try {
            insert duplicateContact;
            System.assert(false, 'Expected a DMLException due to duplicate email, but no exception was thrown');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('A Contact with this Email already exists'),
                          'Error message should match the trigger logic.');
        }
        Test.stopTest();
    }

    @isTest
    static void testAllowUniqueContacts() {
        Contact uniqueContact = new Contact(
            FirstName = 'Alice',
            LastName = 'Smith',
            Email = 'alice.smith@example.com'
        );

        Test.startTest();
        insert uniqueContact;
        Test.stopTest();

        // Verify that the contact was inserted successfully
        Contact insertedContact = [SELECT Id FROM Contact WHERE Id = :uniqueContact.Id];
        System.assertNotEquals(null, insertedContact, 'Unique contact should be inserted successfully.');
    }

    @isTest
    static void testDuplicateCheckOnUpdate() {
        // Fetch the existing Contact from setup data
        Contact existingContact = [SELECT Id, Email FROM Contact WHERE Email = 'john.doe@example.com' LIMIT 1];

        // Insert a new Contact with a different email
        Contact newContact = new Contact(
            FirstName = 'Michael',
            LastName = 'Brown',
            Email = 'michael.brown@example.com'
        );
        insert newContact;

        // Attempt to update newContact's email to an existing one (existingContact's email)
        newContact.Email = 'john.doe@example.com';

        Test.startTest();
        try {
            update newContact;
            System.assert(false, 'Expected a DMLException due to duplicate email on update, but none was thrown');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('A Contact with this Email already exists'),
                          'Error message should match the trigger logic.');
        }
        Test.stopTest();
    }

}