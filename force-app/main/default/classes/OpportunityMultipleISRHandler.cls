// Apexify -- Surya -- Ticket #51 -- Created handler class to check if multiple ISR's are part of the opportunity owner

public without sharing class OpportunityMultipleISRHandler {
    
    public static void validateISR(List<Opportunity> oppList) {
        
        // Collect owner IDs
        Set<Id> ownerIds = new Set<Id>();
        for (Opportunity opp : oppList) {
            if (opp.OwnerId != null) {
                ownerIds.add(opp.OwnerId);
            }
        }
        
        if (ownerIds.isEmpty()) return;
        
        // Query Default Opportunity Team settings for these owners
        List<UserTeamMember> defaultTeamList = [
            SELECT Id, OwnerId, UserId, TeamMemberRole,User.UserRole.name
            FROM UserTeamMember
            WHERE OwnerId IN :ownerIds
        ];
        
        // Count ISR per Owner
        Map<Id, Integer> ownerToISRCount = new Map<Id, Integer>();
        Map<Id,Integer> OwnerToTeams = new Map<Id,Integer>();
        for (UserTeamMember utm : defaultTeamList) {
            if(utm.TeamMemberRole == 'ISR' && utm.User.UserRole != null && utm.User.UserRole.name.contains('ISR')){
                Integer count = ownerToISRCount.get(utm.OwnerId);
                ownerToISRCount.put(utm.OwnerId, (count == null ? 1 : count + 1));
            }
            String roleName = utm.User.UserRole != null ? utm.User.UserRole.Name : '';
            if(utm.TeamMemberRole == 'Opportunity Owner' && (roleName.contains('ISR') ||
               roleName.contains('Solutions Architect') ||
               roleName.contains('Sales Engineer'))){
                   Integer count = OwnerToTeams.get(utm.OwnerId);
                   OwnerToTeams.put(utm.OwnerId, (count == null ? 1 : count + 1));
               }
            
        }
        
        // Validate per Opportunity
        for (Opportunity opp : oppList) {
            Integer isrCount = ownerToISRCount.get(opp.OwnerId);
            Integer isOwnerCount = OwnerToTeams.get(opp.OwnerId);
            if (isrCount != null && isrCount > 1) {
                String validationMessage = System.Label.Opportunity_Team_Member_Validation;
                opp.addError(validationMessage);
            }
            else if(isOwnerCount != null && isOwnerCount > 0){
                String validationMessage = System.Label.opp_Team_Validation;
                opp.addError(validationMessage);            
            }
        }
    }

    public static void createSplitRecordsDefault(List<Opportunity> oppList) {
        Set<Id> oppIds = new Set<Id>();
        for(Opportunity opp:oppList){
            oppIds.add(opp.id);
        }
        Map<Id,List<OpportunityTeamMember>> OppIdToTeams = new Map<Id,List<OpportunityTeamMember>>();
        List<OpportunityTeamMember> oppTeamMember = [select id,OpportunityId,Opportunity.OwnerId,UserId from OpportunityTeamMember where OpportunityId In:oppIds AND TeamMemberRole = 'Opportunity Owner'];
        for(OpportunityTeamMember oppTeam:oppTeamMember){
            Boolean isOwner = oppTeam.UserId == oppTeam.Opportunity.OwnerId;
            if (isOwner) continue;
            
            if (!OppIdToTeams.containsKey(oppTeam.OpportunityId)) {
                OppIdToTeams.put(oppTeam.OpportunityId, new List<OpportunityTeamMember>());
            }
            OppIdToTeams.get(oppTeam.OpportunityId).add(oppTeam);
            
            
        }
        List<OpportunitySplitType> splitType = [select id from OpportunitySplitType where DeveloperName = 'Revenue'];
        if (splitType.isEmpty()) return;
        List<OpportunitySplit> splitsToInsert = new List<OpportunitySplit>();
        for(Id oppId:OppIdToTeams.keyset()){
            List<OpportunityTeamMember> oppTeams = OppIdToTeams.get(oppId);
            for(OpportunityTeamMember oppTeam:oppTeams){
                OpportunitySplit oppSplit = new OpportunitySplit();
                oppSplit.OpportunityId = oppId;
                oppSplit.SplitTypeId = splitType[0].Id;
                oppSplit.SplitOwnerId = oppTeam.UserId;
                oppSplit.SplitPercentage = 0;
                splitsToInsert.add(oppSplit);
            }
        }
        if (!splitsToInsert.isEmpty()) {
            insert splitsToInsert;
        }
        updateExistingSplits(OppIdToTeams.keyset());
        
    }
    
    public static void updateExistingSplits(Set<Id> oppIds){
        List<OpportunitySplit> existingSplits = [select id,SplitPercentage,OpportunityId,Opportunity.OwnerId,SplitOwnerId,SplitOwner.UserRole.name from OpportunitySplit where OpportunityId In:oppIds order by createddate DESC];
        List<OpportunitySplit> splitsToUpdate = new List<OpportunitySplit>();
        Map<Id,List<OpportunitySplit>> oppToSplit = new Map<Id,List<OpportunitySplit>>();
        for(OpportunitySplit updateSplit:existingSplits){
            if(!oppToSplit.containskey(updateSplit.OpportunityId)){
                oppToSplit.put(updateSplit.OpportunityId,new List<OpportunitySplit>());
            }
            oppToSplit.get(updateSplit.OpportunityId).add(updateSplit);
            
            
        }
        
       /* for (Id oppId : oppToSplit.keySet()) {
            
            Integer size = oppToSplit.get(oppId).size();
            Decimal base = (100.0 / size).setScale(2, RoundingMode.DOWN);   
            Decimal runningTotal = 0;
            Integer index = 0;
            
            for (OpportunitySplit oppSp : oppToSplit.get(oppId)) {
                
                OpportunitySplit opps = new OpportunitySplit();
                opps.Id = oppSp.Id;
                
                Decimal pct;
                if (index == size - 1) {
                    // last record gets the remainder
                    pct = 100 - runningTotal;
                }
                else {
                    pct = base;
                }
                
                runningTotal += pct;
                opps.SplitPercentage = pct;
                splitsToUpdate.add(opps);
                
                index++;
            }
        }*/
        for (Id oppId : oppToSplit.keySet()) {
            List<OpportunitySplit> currentSplits = oppToSplit.get(oppId);
            
            // 1. Count Non-ISRs
            Integer nonIsrCount = 0;
            for (OpportunitySplit os : currentSplits) {
                if (os.SplitOwner.UserRole != null && !os.SplitOwner.UserRole.Name.contains('ISR')) {
                    nonIsrCount++;
                }
            }
            
            // 2. Decide the Base
            // If no AEs exist yet, the ISR stays at 100. 
            // If AEs exist, they split the 100.
            Decimal base = (nonIsrCount > 0) ? (100.0 / nonIsrCount).setScale(2, RoundingMode.DOWN) : 100.0;
            
            Decimal runningTotal = 0;
            Integer nonIsrProcessedCount = 0;
            
            for (OpportunitySplit oppSp : currentSplits) {
                OpportunitySplit opps = new OpportunitySplit();
                opps.Id = oppSp.Id;
                
                Boolean isISR = oppSp.SplitOwner.UserRole != null && oppSp.SplitOwner.UserRole.Name.contains('ISR');
                Decimal pct;
                
                // NEW LOGIC: Only zero out the ISR if there is someone else to take the credit
                if (isISR && nonIsrCount > 0) {
                    pct = 0;
                } 
                else if (isISR && nonIsrCount == 0) {
                    // ISR is alone, they MUST be 100%
                    pct = 100;
                }
                else {
                    nonIsrProcessedCount++;
                    if (nonIsrProcessedCount == nonIsrCount) {
                        pct = 100 - runningTotal;
                    } else {
                        pct = base;
                    }
                    runningTotal += pct;
                }
                
                opps.SplitPercentage = pct;
                splitsToUpdate.add(opps);
            }
        }
        update splitsToUpdate;
        
    }
    
    
}