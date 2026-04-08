global class CloseLostOpportunitiesScehdule implements Schedulable {
    global void execute(SchedulableContext sc) {
        List<Opportunity> oppsToUpdate = [SELECT Id, StageName, LastModifiedDate 
                                          FROM Opportunity 
                                          WHERE StageName != 'Closed Lost' 
                                          AND LastModifiedDate <= LAST_N_DAYS:30];

        if (!oppsToUpdate.isEmpty()) {
            for (Opportunity opp : oppsToUpdate) {
                opp.StageName = 'Closed Lost';
            }
            update oppsToUpdate;
        }
    }
}