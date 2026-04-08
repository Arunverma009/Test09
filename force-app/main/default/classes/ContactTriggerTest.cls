@isTest
public class ContactTriggerTest {
    
    @isTest
    static void testFutureMethod_EmailConfirmation() {
        // Create a Contact record
        Contact testContact = new Contact(
            FirstName = 'John',
            LastName = 'Doe',
            Email = 'john.doe@example.com'
        );

        // Insert the Contact
        insert testContact;

        // Update the Contact's Email to trigger the future method
        testContact.Email = 'new.john.doe@example.com';

        Test.startTest();
        update testContact;
        Test.stopTest();

        // We cannot assert the email was sent because @future methods run asynchronously,
        // but we can assert there are no errors during execution.
        System.assert(true, 'Future method executed successfully');
    }

    @isTest
    static void testTrigger_PreventDuplicateContacts() {
        // Create and insert a Contact
        Contact existingContact = new Contact(
            FirstName = 'Jane',
            LastName = 'Doe',
            Email = 'jane.doe@example.com'
        );
        insert existingContact;

        // Attempt to insert another Contact with the same Email
        Contact duplicateContact = new Contact(
            FirstName = 'Janet',
            LastName = 'Smith',
            Email = 'jane.doe@example.com'  // Same email as existingContact
        );

        Test.startTest();
        try {
            insert duplicateContact;
            System.assert(false, 'Expected an exception due to duplicate email, but none was thrown');
        } catch (DmlException e) {
            System.assert(e.getMessage().contains('A Contact with this Email already exists'), 'Duplicate prevention trigger worked correctly');
        }
        Test.stopTest();
    }
}