public with sharing class LinkedinIntgration {
    @AuraEnabled
    public static String  getProfileInfo(){
        Http http = new Http(); 
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:LinkedIn/v2/userinfo');
        req.setMethod('GET');
        Httpresponse res = http.send(req);
        if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            System.debug('Response from Linkedin API: ' + res.getBody());
            return res.getBody();

        } else { 
            System.debug('Error from Linkedin API: ' + res.getStatus());
            System.debug('Response body: ' + res.getBody());
            throw new AuraHandledException('LinkedIn API error: ' + res.getBody());

        }

    }
}