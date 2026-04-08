public  class EmployeeHandler {
    public static void presentEmployeeCount(List<Employee__c> empList)
    {
      Set<Id> accIds = new Set<Id>();
      for(Employee__c emp: empList)
      {
         if(emp.Account__c!= null)
         {
          accIds.add(emp.Account__c);
         }
      }
      List<Account> accList = new List<Account>();
      if(!accIds.isEmpty())
      {
        
        for(Account acc:[Select Id,Present_Employee_Count__c,(Select Id from Employees__r) from Account where Id IN: accIds])
        {
            System.debug('accList'+acc.Employees__r);
            acc.Present_Employee_Count__c = acc.Employees__r.size();
            accList.add(acc);
        }
      }
      if(!accList.isEmpty())
      {
         update accList;
      }
    }
    
    public static void leftEmployeeCount(List<Employee__c> empList) 
    {
    Set<Id> accountIds = new Set<Id>();
    for (Employee__c emp : empList) {
        if (emp.Account__c != null) {
            accountIds.add(emp.Account__c);
        }
    }
    
    List<Account> accountsToUpdate = [SELECT Id,Left_Employee_Count__c FROM Account WHERE Id IN :accountIds];
    for (Account acc : accountsToUpdate) {
        acc.Left_Employee_Count__c = (acc.Left_Employee_Count__c!= null ? acc.Left_Employee_Count__c : 0) + 1;
    }
    if (!accountsToUpdate.isEmpty()) {
        update accountsToUpdate;
    }

    }

    public static void UndeleteAccount(List<Employee__c> empList)
    {
        /*List<Employee__c> newEmpList = new List<Employee__c>();
        //Set<Id> empIds = new Set<Id>();
        for(Employee__c emp : empList)
        {
            emp.Active__c ='True';
            newEmpList.add(emp);
            //empIds.add(emp.Id);

        }
       /* for(Employee__c emp:[Select Id from Employee__c where ID IN: empIds])
        {
            emp.Active__c ='True';
            newEmpList.add(emp);
        }
       
      if(!newEmpList.isEmpty())
      {
          Update newEmpList;
      }
          */
    }
}