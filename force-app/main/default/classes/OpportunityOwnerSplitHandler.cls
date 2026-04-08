public without sharing class OpportunityOwnerSplitHandler {
    
    public static void recalculateSplits(List<OpportunityTeamMember> otmNewList,Map<Id, OpportunityTeamMember> oldMap,String triggerContext) {
        
        Set<Id> oppIds = new Set<Id>();
        List<OpportunitySplit> splitsToInsert = new List<OpportunitySplit>();
        List<OpportunitySplitType> splitType = [select id from OpportunitySplitType where DeveloperName = 'Revenue'];
        if(splitType.isEmpty()){
            return;
        }
        for(OpportunityTeamMember oppTeam:otmNewList){
            oppIds.add(oppTeam.OpportunityId);
            if(((triggerContext == 'INSERT' || triggerContext == 'UNDELETE') && oppTeam.TeamMemberRole == 'Opportunity Owner') || (triggerContext == 'UPDATE' && oppTeam.TeamMemberRole == 'Opportunity Owner' && oldMap.get(oppTeam.Id).TeamMemberRole != 'Opportunity Owner')){
                OpportunitySplit oppSplit = new OpportunitySplit();
                oppSplit.OpportunityId = oppTeam.OpportunityId;
                oppSplit.SplitTypeId = splitType[0].Id;
                oppSplit.SplitOwnerId = oppTeam.UserId;
                oppSplit.SplitPercentage = 0;
                splitsToInsert.add(oppSplit);
            }
        }
          if (!splitsToInsert.isEmpty()) {
        insert splitsToInsert;
    }
        OpportunityMultipleISRHandler.updateExistingSplits(oppIds);
   
    }
    
}