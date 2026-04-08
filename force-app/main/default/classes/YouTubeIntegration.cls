public class YouTubeIntegration { 

        @AuraEnabled 
        public static String  fetchVideos(String searchTerm) { 
        String apiKey = 'AIzaSyCDilTP9Lwj5PuyjfOm3SANfwUKmxxsx-o'; 
        String baseUrl = ' https://www.googleapis.com/youtube/v3/search'; 
        String queryParams = '?part=snippet&q=' + EncodingUtil.urlEncode (searchTerm,'UTF-8') + '&type=video&maxResults=5&key='+apiKey; 

        Http http = new Http(); 
        HttpRequest request = new HttpRequest(); 
        request.setEndpoint(baseUrl + queryParams); 
        request.setMethod('GET'); 

        try{ 

            HttpResponse response = http.send(request); 

            if (response.getStatusCode() == 200) { 

                System.debug('Response: ' + response.getBody()); 

                return response.getBody(); 

            } else { 

                System.debug('Error fetching videos: ' + response.getStatus()); 

                throw new CalloutException('Error fetching videos: ' + response.getStatus()); 

            } 

        } catch (Exception e) { 

            System.debug('Callout failed: ' + e.getMessage()); 

            throw new CalloutException('Callout failed: ' + e.getMessage()); 

        } 

    } 

}