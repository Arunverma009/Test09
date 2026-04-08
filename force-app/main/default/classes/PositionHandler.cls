public  class PositionHandler {
    public static void updateField(List <position__c> newList) 
    {
      for(position__c pos: newList)
      {
        if(pos.Open_Date__c == null)
        {
         pos.Open_Date__c = System.today();
        }
        if(pos.Min_Pay__c == null)
        {
         pos.Min_Pay__c = 10000;
        }
        if(pos.Max_Pay__c == null)
        {
         pos.Max_Pay__c = 150000;
        }  
        
      }
    }
}