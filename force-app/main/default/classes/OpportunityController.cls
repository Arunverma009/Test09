/*
 ******************************************************
 * @Name of the Class: OpportunityController.cls
 * @description      : Opportunity Handler for Stage
 * @Author           : Arun Kumar
 * @Created Date     : 27-01-2025
 ******************************************************
 */

public without sharing class OpportunityController{ 
    @AuraEnabled
// Fetching the opportunity record related to an account.
    public static List<Opportunity> getOpportunitiesForAccount(Id accountId)
    {
      return [Select Id,Name,CloseDate,StageName,Amount from Opportunity WHERE AccountId=:accountId];        
    }
    @AuraEnabled
// Fetching the Opportunity stage to be updated with the new stage.
    public static void updateOpportunityStages(List<Id> opportunityIds, String newStage) {
        List<Opportunity> opportunitiesToUpdate = [SELECT Id, StageName FROM Opportunity WHERE Id IN :opportunityIds];
        for (Opportunity opp : opportunitiesToUpdate) {
            opp.StageName = newStage; 
        }
        update opportunitiesToUpdate;
    }
// Stage Picklist to be displayed
    @AuraEnabled
    public static List<String> getPicklistValues() {
        Schema.DescribeFieldResult fieldResult = Opportunity.StageName.getDescribe();
        List<Schema.PicklistEntry> picklistEntries = fieldResult.getPicklistValues();
        List<String> picklistValues = new List<String>();
        for (Schema.PicklistEntry entry : picklistEntries) {
            picklistValues.add(entry.getLabel());
        }
        return picklistValues;
    }
}