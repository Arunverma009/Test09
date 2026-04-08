public class BitCoinPriceController {
    
    public static Map<String,Object> getBitcoinPrices(){
        try{
            Http http = new Http();
            httpRequest req = new httpRequest();
            req.setEndpoint('callout:Genderize/?name=arun');
            req.setmethod('GET');
            HttpResponse response = http.send(req);
            if(response.getStatusCode() == 200) {
                Map<String, Object> result = (Map<String, Object>) JSON.deserializeUntyped(response.getBody());
                System.debug('Result'+result);
                return result;
               
            } else {
                throw new CalloutException('Error during API Call: ' + response.getStatusCode());
            }
        }
        catch(exception e)
        { 
           throw new CalloutException('Error during API Call: '+e.getMessage());                 
        }
    }

}