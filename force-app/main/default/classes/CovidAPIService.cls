public without sharing class CovidAPIService {
    @AuraEnabled
    public static string getCovidSummary() {
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Covid/v1/us/daily.json');
        req.setMethod('GET');
        HttpResponse res = http.send(req);
        System.debug('Response Status Code: ' + res.getStatusCode());
        System.debug('Response Body: ' + res.getBody());
        if (res.getStatusCode() == 200) {
            return res.getBody();
        } else {
            throw new AuraHandledException('API call failed with status: ' + res.getStatus() + ' (' + res.getStatusCode() + ')');
        }

    }
}