public class OpportunitySendToExternalSystem implements Queueable, Database.AllowsCallouts {

    private List<Id> oppIds;

    public OpportunitySendToExternalSystem(List<Id> opportunityIds) {
        this.oppIds = opportunityIds;
    }

    public void execute(QueueableContext context) {
        List<Opportunity> opportunities = [
            SELECT Id, Name, StageName, Amount, CloseDate
            FROM Opportunity
            WHERE Id IN :oppIds
        ];

        for (Opportunity opp : opportunities) {
            sendToWebhook(opp);
        }
    }

    private void sendToWebhook(Opportunity opp) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://webhook.site/733cef27-c827-4a8e-93bc-84303f62e2ea');
        req.setMethod('POST');
        req.setHeader('Content-Type', 'application/json');

        Map<String, Object> payload = new Map<String, Object>{
            'id' => opp.Id,
            'name' => opp.Name,
            'stage' => opp.StageName,
            'amount' => opp.Amount,
            'closeDate' => String.valueOf(opp.CloseDate)
        };

        req.setBody(JSON.serialize(payload));

        Http http = new Http();
        try {
            HttpResponse res = http.send(req);
            System.debug('Webhook response: ' + res.getBody());
        } catch (Exception e) {
            System.debug('Webhook callout failed: ' + e.getMessage());
        }
    }

    public static void sendOpportunities(List<Opportunity> oppList) {
        List<Id> ids = new List<Id>();
        for (Opportunity opp : oppList) {
            ids.add(opp.Id);
        }
        System.enqueueJob(new OpportunitySendToExternalSystem(ids));
    }
}