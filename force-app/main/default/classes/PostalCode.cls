public with sharing class PostalCode {

    public class PostOffice {
        @Auraenabled public String Name;
        @AuraEnabled public String Description;
        @AuraEnabled public String BranchType;
        @AuraEnabled public String DeliveryStatus;
        @AuraEnabled public String Circle;
        @AuraEnabled public String District;
        @AuraEnabled public String Division;
        @AuraEnabled public String Region;
        @AuraEnabled public String Block;
        @AuraEnabled public String State;
        @AuraEnabled public String Country;
        @AuraEnabled public String Pincode;
    }

    public class ApiResponse {
        @AuraEnabled public String Message;
        @AuraEnabled public String Status;
        @AuraEnabled public List<PostOffice> PostOffice;
    }

    @AuraEnabled
    public static ApiResponse getLocationFromPinCode(String pincode) {
        return fetchFromPostalAPI('pincode/' + EncodingUtil.urlEncode(pincode, 'UTF-8'));
    }

    @AuraEnabled
    public static ApiResponse getDetailsByPostOfficeName(String postOfficeName) {

        String processedName = postOfficeName.trim().replace(' ', '%20');
        return fetchFromPostalAPI('postoffice/' + processedName);
    }

    public static ApiResponse fetchFromPostalAPI(String endpointPath) {
        try {
            Http http = new Http();
            HttpRequest req = new HttpRequest();
            req.setEndpoint('callout:PostofficeAPI/' + endpointPath);
            req.setMethod('GET');
            req.setTimeout(10000);
            req.setHeader('Content-Type', 'application/json');
            HttpResponse res = http.send(req);
            System.debug('Response Status Code: ' + res.getStatusCode());
            System.debug('Response Body: ' + res.getBody());

            if (res.getStatusCode() == 200) {
                List<ApiResponse> responseList = (List<ApiResponse>) JSON.deserialize(res.getBody(), List<ApiResponse>.class);
                if (responseList != null && !responseList.isEmpty()) {
                    ApiResponse result = responseList[0];
                    if (result.Status == '500') {
                        throw new AuraHandledException('No records found: ' + result.Message);
                    }
                    return result;
                } else {
                    throw new AuraHandledException('No data received from API');
                }
            } else {
                throw new AuraHandledException('API call failed with status: ' + res.getStatus() + ' (' + res.getStatusCode() + ')');
            }
        } catch (Exception e) {
            System.debug('Exception in fetchFromPostalAPI: ' + e.getMessage());
            throw new AuraHandledException('Error: ' + e.getMessage());
        }
    }
}