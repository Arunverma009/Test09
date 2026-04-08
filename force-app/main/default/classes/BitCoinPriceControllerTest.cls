@isTest
private class BitCoinPriceControllerTest {


    private class MockHttpResponseGenerator implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setHeader('Content-Type', 'application/json');
            res.setBody('{"bpi": {"USD": {"rate": "43000.00"}}}');
            res.setStatusCode(200);
            return res;
        }
    }

    @isTest
    static void testGetBitcoinPricesSuccess() {
        // Register the mock
        Test.setMock(HttpCalloutMock.class, new MockHttpResponseGenerator());

        Test.startTest();
        Map<String, Object> result = BitCoinPriceController.getBitcoinPrices();
        Test.stopTest();

        System.assertNotEquals(null, result);
        System.assert(result.containsKey('bpi'), 'Expected key "bpi" in response');
    }


    private class ErrorMockResponse implements HttpCalloutMock {
        public HTTPResponse respond(HTTPRequest req) {
            HttpResponse res = new HttpResponse();
            res.setStatusCode(500);
            res.setBody('{"error":"Internal Server Error"}');
            return res;
        }
    }

    @isTest
    static void testGetBitcoinPricesFailure() {
        Test.setMock(HttpCalloutMock.class, new ErrorMockResponse());

        Test.startTest();
        try {
            BitCoinPriceController.getBitcoinPrices();
            System.assert(false, 'Expected a CalloutException to be thrown');
        } catch (CalloutException e) {
            System.assert(e.getMessage().contains('Error during API Call'), 'Expected exception message to indicate callout error');
        }
        Test.stopTest();
    }
}