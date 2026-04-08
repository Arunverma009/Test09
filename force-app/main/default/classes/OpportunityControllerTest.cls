/*
 ******************************************************
 * @Name of the Class: OpportunityControllerTest.cls
 * @description      : Test Class Opportunity Handler for Stage 
 * @Author           : Arun Kumar
 * @Created Date     : 27-01-2025
 ******************************************************
 */

@isTest
public with sharing class OpportunityControllerTest {
    @isTest
    static void testInsertOpportunityStages() {
        // Create a test account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create test opportunities
        List<Opportunity> testOpportunities = new List<Opportunity>{
            new Opportunity(Name = 'Opportunity 1', StageName = 'Prospecting', CloseDate = Date.today().addDays(30), AccountId = testAccount.Id),
            new Opportunity(Name = 'Opportunity 2', StageName = 'Negotiation/Review', CloseDate = Date.today().addDays(15), AccountId = testAccount.Id)
        };
        insert testOpportunities;

        // Test the getOpportunitiesForAccount method
        Test.startTest();
        List<Opportunity> result = OpportunityController.getOpportunitiesForAccount(testAccount.Id);
        Test.stopTest();

        // Assertions
        System.assertEquals(2, result.size(), 'Should return 2 opportunities');
        System.assertEquals('Prospecting', result[0].StageName, 'First opportunity stage should be Prospecting');
        System.assertEquals('Negotiation/Review', result[1].StageName, 'Second opportunity stage should be Negotiation/Review');
    }

    @isTest
    static void testUpdateOpportunityStages() {
        // Create a test account
        Account testAccount = new Account(Name = 'Test Account');
        insert testAccount;

        // Create test opportunities
        List<Opportunity> testOpportunities = new List<Opportunity>{
            new Opportunity(Name = 'Opportunity 1', StageName = 'Prospecting', CloseDate = Date.today().addDays(30), AccountId = testAccount.Id),
            new Opportunity(Name = 'Opportunity 2', StageName = 'Negotiation/Review', CloseDate = Date.today().addDays(15), AccountId = testAccount.Id)
        };
        insert testOpportunities;

        // Update the stage using the method
        List<Id> opportunityIds = new List<Id>{testOpportunities[0].Id, testOpportunities[1].Id};
        Test.startTest();
        OpportunityController.updateOpportunityStages(opportunityIds, 'Closed Won');
        Test.stopTest();

        // Query updated opportunities
        List<Opportunity> updatedOpportunities = [SELECT Id, StageName FROM Opportunity WHERE Id IN :opportunityIds];

        // Assertions
        for (Opportunity opp : updatedOpportunities) {
            System.assertEquals('Closed Won', opp.StageName, 'Stage should be updated to Closed Won');
        }
    }

    @isTest
    static void testGetPicklistValues() {
        // Test the getPicklistValues method
        Test.startTest();
        List<String> picklistValues = OpportunityController.getPicklistValues();
        Test.stopTest();

        // Assertions
        System.assert(picklistValues != null && picklistValues.size() > 0, 'Picklist values should not be null or empty');
        System.assert(picklistValues.contains('Prospecting'), 'Picklist should contain "Prospecting"');
    }
}