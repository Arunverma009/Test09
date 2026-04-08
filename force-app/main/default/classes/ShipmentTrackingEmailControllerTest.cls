@isTest
private class ShipmentTrackingEmailControllerTest {
    
    @TestSetup
    static void setupTestData() {
        // Create Account
        Account testAccount = new Account(
            Name = 'Test Account'
        );
        insert testAccount;
        Opportunity opp = new Opportunity(Name='Test Opp', AccountId=testAccount.Id, StageName='Prospecting', CloseDate=Date.today().addDays(10));
        insert opp;

        varcpq__Sales_Order__c testSalesOrder = new varcpq__Sales_Order__c(
            varcpq__Client__c = testAccount.Id,
            Name = 'Test SO',
            varcpq__Opportunity__c = opp.Id,
            CurrencyIsoCode = 'USD',
            Billing_Email__c = 'bill@example.com',
            Shipping_Email__c = 'ship@example.com',
            Automated_Shipping_Notification_Emails__c = 'test@test.com'
        );
      insert testSalesOrder;
        
        // Create Purchase Order
        varcpq__Purchase_Order__c testPurchaseOrder = new varcpq__Purchase_Order__c(
            varcpq__PO_Status__c = 'Pending PO Generation',
            varcpq__Sales_Order__c = testSalesOrder.Id,
            varcpq__Ship_To_Account__c = testAccount.Id
        );
        insert testPurchaseOrder;
        
        // Create Shipment Tracking records
        List<Shipment_Tracking__c> shipments = new List<Shipment_Tracking__c>();
        
        shipments.add(new Shipment_Tracking__c(
            Purchase_Order__c = testPurchaseOrder.Id,
            Part_Number__c = 'PART-001',
            Shipping_Method__c = 'FedEx Ground',
            Tracking_Number__c = '123456789',
            Ship_Date__c = Date.today(),
            Serial_Numbers__c = 'SN001'
        ));
        
        shipments.add(new Shipment_Tracking__c(
            Purchase_Order__c = testPurchaseOrder.Id,
            Part_Number__c = 'PART-002',
            Shipping_Method__c = 'FedEx Ground',
            Tracking_Number__c = '987654321',
            Ship_Date__c = Date.today(),
            Serial_Numbers__c = 'SN002'
        ));
        
        shipments.add(new Shipment_Tracking__c(
            Purchase_Order__c = testPurchaseOrder.Id,
            Part_Number__c = 'PART-003',
            Shipping_Method__c = 'FedEx Ground',
            Tracking_Number__c = '111222333',
            Ship_Date__c = Date.today(),
            Serial_Numbers__c = 'SN003'
        ));
        
        shipments.add(new Shipment_Tracking__c(
            Purchase_Order__c = testPurchaseOrder.Id,
            Part_Number__c = 'PART-004',
            Shipping_Method__c = 'FedEx Ground',
            Tracking_Number__c = '444555666',
            Ship_Date__c = Date.today(),
            Serial_Numbers__c = 'SN004'
        ));
        
        shipments.add(new Shipment_Tracking__c(
            Purchase_Order__c = testPurchaseOrder.Id,
            Part_Number__c = 'PART-005',
            Shipping_Method__c = 'FedEx Ground',
            Tracking_Number__c = '777888999',
            Ship_Date__c = Date.today(),
            Serial_Numbers__c = 'SN005'
        ));
        
        insert shipments;
    }
    
    
    @isTest
    public static void testAllShipmentRecords() {
        Shipment_Tracking__c shipment = [
            SELECT Id 
            FROM Shipment_Tracking__c 
            WHERE Part_Number__c = 'PART-001' 
            LIMIT 1
        ];
        
        Test.startTest();
        
        ShipmentTrackingEmailController controller = new ShipmentTrackingEmailController();
        controller.shipmentTrackingId = shipment.Id;
        
        List<ShipmentTrackingEmailController.ShipmentWrapper> allRecords = controller.allShipmentRecords;
        Integer recordCount = controller.recordCount;
        
        Test.stopTest();
        
        System.assertEquals(5, allRecords.size(), 'Should have 5 shipment records');
        System.assertEquals(5, recordCount, 'Record count should be 5');
    }
}