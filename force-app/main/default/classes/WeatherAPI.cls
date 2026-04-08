public with sharing class WeatherAPI {

    public class WeatherResponse {
        @AuraEnabled public Location location;
        @AuraEnabled public Current current;
    }

    public class Location {
        @AuraEnabled public String name;
        @AuraEnabled public String region;
        @AuraEnabled public String country;
        @AuraEnabled public String localtime;
    }

    public class Current {
        @AuraEnabled public Double temp_c;
        @AuraEnabled public Condition condition;
        @AuraEnabled public Double wind_kph;
        @AuraEnabled public Double humidity;
    }

    public class Condition {
        @AuraEnabled public String text;
        @AuraEnabled public String icon;
    }

    @AuraEnabled
    public static WeatherResponse getWeatherInformation(String city) {
        Http http = new Http();
        
        HttpRequest req = new HttpRequest();
        req.setEndpoint('callout:Weather/current.json?q=' + EncodingUtil.urlEncode(city, 'UTF-8'));
        req.setMethod('GET');
        HttpResponse res = http.send(req);

        if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
            System.debug('Response from Weather API: ' + res.getBody());
            return (WeatherResponse)JSON.deserialize(res.getBody(), WeatherResponse.class);

        } else {
            throw new CalloutException('Weather API error: ' + res.getStatus());
        }
    }
}