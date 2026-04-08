public class CalloutSalesforceToAnotherSalesforce {
    public static void sendCalloutToSalesforce2(){
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.SetEndpoint('callout:SecondorgAccess/services/data/v62.0/sobjects/Account/');
        req.setMethod('POST'); 
        req.setHeader('Content-type','application/json');
        req.setBody('{"Name":"Test user"}');
    
        HttpResponse res = new HttpResponse();
        res = Http.send(req);
        System.debug('@@response'+res);
        
        
    }

}