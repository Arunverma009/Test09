/*
 ******************************************************
 * @Name of the Class: ContactFieldTest.cls
 * @description      : If Description is empty, then populate it with Firstname + Lastname
 * @Author           : Arun Kumar
 * @Created Date     : 10-02-2025
 ******************************************************
 */



@isTest
public class ContactFieldTest {
    @isTest
    static void testPopulateDescription() {
        // Create a Contact record without Description
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com'
        );

        // Insert the Contact
        Test.startTest();
        insert testContact;
        Test.stopTest();

        // Retrieve the inserted Contact
        Contact insertedContact = [SELECT Id, FirstName, LastName, Description 
                                   FROM Contact WHERE Id = :testContact.Id];

        // Assert that the Description field is populated correctly
        System.assertEquals('John Doe', insertedContact.Description, 'Description should be auto-populated with FirstName and LastName');
    }

    @isTest
    static void testDescriptionNotOverwritten() {
        // Create a Contact with a predefined Description
        Contact testContact = new Contact(
            FirstName = 'Alice',
            LastName = 'Smith',
            Email = 'alice.smith@example.com',
            Description = 'Custom Description'
        );

        // Insert the Contact
        Test.startTest();
        insert testContact;
        Test.stopTest();

        // Retrieve the inserted Contact
        Contact insertedContact = [SELECT Id, FirstName, LastName, Description 
                                   FROM Contact WHERE Id = :testContact.Id];

        // Assert that the Description field remains unchanged
        System.assertEquals('Custom Description', insertedContact.Description, 'Description should not be overwritten if already set');
    }
}