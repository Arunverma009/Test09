public class OpportunityEventHandler {
    
    @future(callout=true)
    public static void sendToWebhook(String opportunityId, String name, Decimal amount, String stage) {
        Http http = new Http();
        HttpRequest request = new HttpRequest();

        request.setEndpoint('https://webhook.site/733cef27-c827-4a8e-93bc-84303f62e2ea/receive');
        request.setMethod('POST');
        request.setHeader('Content-Type', 'application/json');

        Map<String, Object> payload = new Map<String, Object>{
            'opportunityId' => opportunityId,
            'name' => name,
            'amount' => amount,
            'stage' => stage
        };

        request.setBody(JSON.serialize(payload));

        try {
            HttpResponse response = http.send(request);
            System.debug('Webhook Response: ' + response.getBody());
        } catch (Exception e) {
            System.debug('Webhook callout failed: ' + e.getMessage());
        }
    }
}