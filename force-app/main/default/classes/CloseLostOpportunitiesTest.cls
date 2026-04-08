@isTest
public class CloseLostOpportunitiesTest {
    @isTest
    static void testScheduledJob() {
        // Create test opportunities
        List<Opportunity> testOpportunities = new List<Opportunity>();
        for (Integer i = 0; i < 5; i++) {
            testOpportunities.add(new Opportunity(
                Name = 'Test Opportunity ' + i,
                StageName = 'Prospecting',
                CloseDate = Date.today().addDays(30) // Future close date
            ));
        }
        insert testOpportunities;

        // Simulate last modified date being older than 30 days
        Test.startTest();
        for (Opportunity opp : testOpportunities) {
            Test.setCreatedDate(opp.Id, Date.today().addDays(-31));
        }
        Test.stopTest();

        // Execute the scheduled job in test context
        Test.startTest();
        String jobId = System.schedule('Test Close Lost Job', '0 0 12 * * ?', new CloseLostOpportunitiesScehdule());
        Test.stopTest();

        // Query updated opportunities
        List<Opportunity> updatedOpps = [SELECT Id, StageName FROM Opportunity WHERE Id IN :testOpportunities];

        // Validate that the opportunities have been updated to 'Closed Lost'
        for (Opportunity opp : updatedOpps) {
            System.assertEquals('Closed Lost', opp.StageName, 'The opportunity stage should be updated to Closed Lost.');
        }
    }
}