public class CL_ToolingAPIUpdate {

    public static final String baseToolingEndpoint = '/services/data/v51.0/tooling';

    // Query Tooling API
    public static HttpResponse queryToolingAPI(String query) {
        String urlString = baseToolingEndpoint + '/query/?q=' + EncodingUtil.urlEncode(query, 'UTF-8');
        return sendRequest(urlString, 'GET', null);
    }

    // Update a Tooling API record
    public static HttpResponse updateToolingAPIRecord(String sObjectType, String recordId, String jsonPayload) {
        String urlString = baseToolingEndpoint + '/sobjects/' + sObjectType + '/' + recordId;
        return sendRequest(urlString, 'PATCH', jsonPayload);
    }

    // Shared HTTP request handler
    private static HttpResponse sendRequest(String relativeUrl, String method, String body) {
        String baseUrl = URL.getOrgDomainUrl().toExternalForm();
        HttpRequest request = new HttpRequest();
        
        request.setEndpoint(baseUrl + relativeUrl);
        request.setMethod(method);
        request.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        request.setHeader('Content-Type', 'application/json');

        if (body != null) {
            request.setBody(body);
        }

        Http http = new Http();
        HttpResponse response = http.send(request);
        return response;
    }
}