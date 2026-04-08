@isTest
public class OpportunityMultipleISRHandlerTest {
    @isTest
    static void testvalidateISR(){
     Id USAccRecType = Schema.SObjectType.Account.getRecordTypeInfosByName().get('US Account').getRecordTypeId();
          Account acc = new Account(Name = 'Test Account',RecordtypeId=USAccRecType);
        insert acc;
  
        Opportunity newOpp = new Opportunity(
            Name = 'Test Opportunity Cad',
            StageName = 'Prospecting',
            CloseDate = Date.today().addDays(30),
            AccountId = acc.Id
        );
        insert newOpp;
        List<Opportunity> opp = [select id,OwnerId from Opportunity order by createddate desc Limit 1];
        
        OpportunityMultipleISRHandler.validateISR(opp);

    }

}