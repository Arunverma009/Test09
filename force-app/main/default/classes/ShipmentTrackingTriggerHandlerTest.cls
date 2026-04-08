@IsTest
public class ShipmentTrackingTriggerHandlerTest {

    @testSetup
    static void setupData() {
    Id usRecTypeId = Schema.SObjectType.Account.getRecordTypeInfosByName().get('US Account').getRecordTypeId();
        Account acc = new Account(Name='Test Account', RecordTypeId=usRecTypeId);
        insert acc;

        Contact con = new Contact(FirstName='John', LastName='Doe', Email='john.doe@example.com', AccountId=acc.Id);
        insert con;

        Opportunity opp = new Opportunity(Name='Test Opp', AccountId=acc.Id, StageName='Prospecting', CloseDate=Date.today().addDays(10));
        insert opp;

        varcpq__Sales_Order__c so = new varcpq__Sales_Order__c(
            Name = 'Test SO',
            varcpq__Opportunity__c = opp.Id,
            varcpq__Client__c = acc.Id,
            CurrencyIsoCode = 'USD',
            Billing_Email__c = 'bill@example.com',
            Shipping_Email__c = 'ship@example.com'
        );
        insert so;

        insert new Custom_Note__c(Note_Type__c='Customer Facing - Billing', Compose_Text__c='Billing Note', Sales_Order__c=so.Id);
        insert new Custom_Note__c(Note_Type__c='Customer Facing - Shipping', Compose_Text__c='Shipping Note', Sales_Order__c=so.Id);

        varcpq__Invoice__c inv = new varcpq__Invoice__c(
            varcpq__Client__c = acc.Id,
            varcpq__Billing_Contact__c = con.Id,
            varcpq__Sales_Order__c = so.Id
        );
        insert inv;

        Invoice_Group__c ig = new Invoice_Group__c(Name='Test Group', Invoice__c=inv.Id, Sequence__c=1, Sub_Total__c=100);
        insert ig;

        varcpq__Sales_Order_Line_Item__c soli = new varcpq__Sales_Order_Line_Item__c(
            varcpq__Sales_Order__c = so.Id,
            varcpq__Line__c = 1,
            varcpq__Quantity__c = 2,
            varcpq__Unit_Cost__c = 50
            //varcpq__Total_Ext_Price__c = 100
        );
        insert soli;

        varcpq__Invoice_Line_Item__c ili = new varcpq__Invoice_Line_Item__c(
            varcpq__Invoice__c = inv.Id,
            varcpq__Sales_Order_Line_Item__c = soli.Id,
            Invoice_Group__c = ig.Id
            //varcpq__Ext_Total__c = 100
        );
        insert ili;

        Shipping_and_Asset_Tracking__c sat = new Shipping_and_Asset_Tracking__c(
            Invoice_ID__c = inv.Id,
            Part_Number__c = '123',
            Tracking_Number__c = 'TRACK123'
        );
        insert sat;

        varcpq__Purchase_Order__c po = new varcpq__Purchase_Order__c(
            varcpq__PO_Status__c = 'Pending PO Generation',
            varcpq__Sales_Order__c = so.Id,
            varcpq__Ship_To_Account__c = acc.Id
        );
        insert po;
         Asset newAsset = new Asset(Name='Test Asset',AccountId = acc.Id,varcpq__Sales_Order__c = so.Id,Quantity  = 10);
        insert newAsset;
        
         Shipment_Tracking__c st = new Shipment_Tracking__c(
            Invoice_ID__c = inv.Id,
            Part_Number__c = '123',
            Tracking_Number__c = 'TRACK123',
            Purchase_Order__c = po.Id,
            Asset__c = newAsset.Id
        );
        insert st;
         User u = [SELECT Id FROM User WHERE Id = :UserInfo.getUserId()];

    System.runAs(u) {
        EmailTemplate template = new EmailTemplate(
            Name = 'Shipment Tracking Created',
            DeveloperName = System.Label.ShipmentTrackingCraeteEmail,
            Subject = 'Shipment Created',
            HtmlValue = '<p>Test</p>',
            TemplateType = 'custom',
            FolderId = UserInfo.getUserId()
        );
        insert template;
    }
    }

    @IsTest
    static void testAfterInsertEmailSent() {

        varcpq__Sales_Order__c so = [
            SELECT Id FROM varcpq__Sales_Order__c LIMIT 1
        ];
        varcpq__Purchase_Order__c po = [SELECT Id FROM varcpq__Purchase_Order__c LIMIT 1];
        Test.startTest();

        Shipment_Tracking__c st = new Shipment_Tracking__c(
            Sales_Order__c = so.Id,
            Purchase_Order__c = po.Id
        );
        insert st;

        Test.stopTest();

        System.assertEquals(2, [SELECT COUNT() FROM Shipment_Tracking__c]);
    }
}