@isTest
private class WeatherAPITest {
    @isTest
    static void testGetWeatherInformation() {
        Test.setMock(HttpCalloutMock.class, new WeatherAPIMock());

        Test.startTest();
        WeatherAPI.WeatherResponse response = WeatherAPI.getWeatherInformation('Hyderabad');
        Test.stopTest();
        
        Test.startTest();
        WeatherAPI.WeatherResponse response2 = WeatherAPI.getWeatherInformation('');
        Test.stopTest();

        System.assertNotEquals(null, response);
        System.assertEquals('Hyderabad', response.location.name);
        System.assertEquals('Sunny', response.current.condition.text);
        System.assertEquals(32.5, response.current.temp_c);
    }
}