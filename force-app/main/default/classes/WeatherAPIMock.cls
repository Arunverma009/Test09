@isTest
global class WeatherAPIMock implements HttpCalloutMock {
    global HTTPResponse respond(HTTPRequest req) {
        HttpResponse res = new HttpResponse();
        res.setHeader('Content-Type', 'application/json');
        res.setStatusCode(200);

        String mockResponse = '{' +
            '"location": {' +
                '"name": "Hyderabad",' +
                '"region": "Telangana",' +
                '"country": "India",' +
                '"localtime": "2025-06-17 18:00"' +
            '},' +
            '"current": {' +
                '"temp_c": 32.5,' +
                '"wind_kph": 10.2,' +
                '"humidity": 55.0,' +
                '"condition": {' +
                    '"text": "Sunny",' +
                    '"icon": "//cdn.weatherapi.com/weather/64x64/day/113.png"' +
                '}' +
            '}' +
        '}';

        res.setBody(mockResponse);
        return res;
    }
}