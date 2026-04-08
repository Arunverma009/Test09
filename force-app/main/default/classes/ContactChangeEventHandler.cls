public with sharing class ContactChangeEventHandler {
    public static void handleContactChangeEvents(List<ContactChangeEvent> contactChangeEventList) {
       List<Task> tasksToInsert = new List<Task>();
        for(ContactChangeEvent c : contactChangeEventList) {
            System.debug('event=>' + c);

            EventBus.ChangeEventHeader header = c.ChangeEventHeader;
            System.debug('Header=>' + header);
            if(header.changetype=='CREATE') {
                System.debug('Header=>' + header);
                for(String recordId: header.recordIds) {
                task newTask = new Task();
                newTask.Subject = 'Contact Change Event Processed';
                newTask.Status = 'Completed';
                newTask.Priority = 'Normal';
                newTask.OwnerId = header.commituser;
                newTask.WhoId = recordId; // Associate the task with the contact
                tasksToInsert.add(newTask);
                System.debug('New Task Created for Contact ID: ' + recordId);
                }
            }
            else if(header.changetype=='UPDATE') {
                for(String field : header.changedFields) {
                    if(field == 'Email') {
                       //Task creation logic for Email field change
                        for(String recordId: header.recordIds) {
                            Task emailChangeTask = new Task();
                            emailChangeTask.Subject = 'Contact Email Updated';
                            emailChangeTask.Status = 'Completed';
                            emailChangeTask.Priority = 'Normal';
                            emailChangeTask.OwnerId = header.commituser;
                            emailChangeTask.WhoId = recordId;
                            tasksToInsert.add(emailChangeTask);
                            System.debug('New Task Created for Email Change on Contact ID: ' + recordId);
                        }
                    }
                }
            }
        }
        
    if(tasksToInsert.size() > 0) {
        insert tasksToInsert;
        System.debug('Tasks inserted: ' + tasksToInsert.size());
      } 
   }
}