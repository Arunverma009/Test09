public class Veriphone {
    
    public static phoneResponse verifyPhone(String phoneNumber) {
        
        String apiKey = getApiKeyFromCustomMetadata();
        
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Veriphone/v2/verify?phone=' + phoneNumber + '&key=' + apiKey);
        req.setMethod('GET');
        HttpResponse res = http.send(req);
        
        if(res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            String responseBody = res.getBody();
            phoneResponse response = (phoneResponse) JSON.deserialize(responseBody, phoneResponse.class);
            System.debug('Response from Veriphone API: ' + response);
            return response;
        } else {
            throw new CalloutException('Error from Veriphone API: ' + res.getStatus());
        }
    }
    
    
    private static String getApiKeyFromCustomMetadata() {
        Veriphone_Config__mdt config = Veriphone_Config__mdt.getInstance('Default');
        if (config != null && String.isNotBlank(config.API_Key__c)) {
            return config.API_Key__c;
        }
        throw new CalloutException('Veriphone API Key not found in Custom Metadata');
    }
    
    public class phoneResponse {
        public String status;
        public String phone;
        public String phone_valid;
        public String phone_type;
        public String phone_region;
        public String country;
        public String country_code;
        public String country_prefix;
        public String international_number;
        public String local_number;
        public String e164;
        public String carrier;
    }
}