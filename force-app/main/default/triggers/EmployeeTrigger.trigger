trigger EmployeeTrigger on Employee__c (before insert,after insert, after update, after delete,after undelete) {

    if(Trigger.isAfter && (Trigger.isInsert || Trigger.isUndelete))
    {
      EmployeeHandler.presentEmployeeCount(Trigger.new);
    }
    if(Trigger.isAfter && Trigger.isDelete)
    {
       // EmployeeHandler.leftEmployeeCount(Trigger.old);
       EmployeeHandler.presentEmployeeCount(Trigger.old);
    } 
   // if(Trigger.isAfter && Trigger.isUndelete)
    {
      //  EmployeeHandler.UndeleteAccount(Trigger.new);

    }
}