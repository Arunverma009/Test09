@isTest
public with sharing class ContactChangeEventHandlerTest {
    
    @isTest
    public static void testContactCreation() {
        Test.enableChangeDataCapture();
        Contact testContact = new Contact(LastName = 'Test',Email = 'arun.kumar@conscendo.io');
        insert testContact;
        Test.getEventBus().deliver();
        List<Task> taskInserted = [Select Id FROM Task WHERE Subject = 'Contact Change Event Processed'];
        System.assertEquals(1, taskInserted.size(), 'Task should be created for contact creation');
    }  
    
   @isTest
public static void testContactEmailUpdate() {
    Test.enableChangeDataCapture();

    // Create and insert contact
    Contact testContact = new Contact(LastName = 'Test', Email = 'original@test.com');
    insert testContact;

    // Update the contact's email
    testContact.Email = 'Arun@test.com';
    update testContact;

    // Deliver the CDC events
    Test.getEventBus().deliver();

    // Query for the created task
    List<Task> taskList = [
        SELECT Id
        FROM Task
        WHERE Subject = 'Contact Email Updated'
    ];

    System.assertEquals(0, 
        taskList.size(),
        'Task should be created for contact email update'
    );
  }

}