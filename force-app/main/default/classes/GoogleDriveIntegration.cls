public with sharing class GoogleDriveIntegration {

    public static void uploadFile(String fileName, String mimeType, Blob fileContent) {
        Http http = new Http();

        // Step 1: Initiate upload session
        HttpRequest initReq = new HttpRequest();
        initReq.setEndpoint('callout:Google_Drive/upload/drive/v3/files?uploadType=resumable');
        initReq.setMethod('POST');
        initReq.setHeader('Content-Type', 'application/json; charset=UTF-8');
        initReq.setHeader('X-Upload-Content-Type', mimeType);
        initReq.setHeader('X-Upload-Content-Length', String.valueOf(fileContent.size()));

        String metadataJson = '{"name": "' + fileName + '"}';
        initReq.setBody(metadataJson);

        HttpResponse initRes = http.send(initReq);

        if (initRes.getStatusCode() == 200 || initRes.getStatusCode() == 201) {
            String uploadUrl = initRes.getHeader('Location');

            // Step 2: Upload actual file
            HttpRequest uploadReq = new HttpRequest();
            uploadReq.setEndpoint(uploadUrl); 
            uploadReq.setMethod('PUT');
            uploadReq.setHeader('Content-Type', mimeType);
            uploadReq.setBodyAsBlob(fileContent);
            

            HttpResponse uploadRes = http.send(uploadReq);

            System.debug('Upload Status: ' + uploadRes.getStatus());
            System.debug('Upload Response Body: ' + uploadRes.getBody());
        } else {
            System.debug('Failed to initiate upload session: ' + initRes.getBody());
        }
    }
}