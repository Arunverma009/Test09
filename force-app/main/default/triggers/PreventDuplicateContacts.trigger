trigger PreventDuplicateContacts on Contact (before insert, before update) {
    if(Trigger.isBefore && (Trigger.isInsert || Trigger.isUpdate)){
        ContactDuplicateChecker.validateUniqueEmails(Trigger.new);
    }
}