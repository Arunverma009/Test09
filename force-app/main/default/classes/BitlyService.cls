public class BitlyService { 

    @AuraEnabled 
    public static String shortenUrl(String longUrl) {    

        HttpRequest req = new HttpRequest(); 

        req.setEndpoint('callout:Bitly/v4/shorten'); 

        req.setMethod('POST');  

        req.setHeader('Content-Type', 'application/json'); 

        Map<String, Object> payload = new Map<String, Object>{ 

            'long_url' => longUrl 

        }; 

        req.setBody(JSON.serialize(payload)); 

        Http http = new Http(); 

        HttpResponse res = http.send(req); 

        if (res.getStatusCode() == 200) { 

            Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(res.getBody()); 

            return (String) result.get('link'); 

        } else { 

            System.debug('Error: ' + res.getBody()); 

            return null; 

        } 

    } 

}