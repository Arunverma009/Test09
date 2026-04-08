public class ShipmentTrackingEmailController {
    
    public Id shipmentTrackingId { get; set; }
    
    // Current Shipment Tracking record
    public Shipment_Tracking__c currentRecord {
        get {
            if (currentRecord == null && shipmentTrackingId != null) {
                currentRecord = [
                    SELECT Id, Name, Part_Number__c, Shipping_Method__c, 
                           Tracking_Number__c, Ship_Date__c, Serial_Numbers__c,
                           CreatedBy.Name, CreatedDate,
                           Purchase_Order__r.varcpq__Sales_Order__c,
                           Asset__r.varcpq__Sales_Order__c,
                           Asset__r.Parent.varcpq__Sales_Order__c
                    FROM Shipment_Tracking__c
                    WHERE Id = :shipmentTrackingId
                    LIMIT 1
                ];
            }
            return currentRecord;
        }
        set;
    }
    
    // Get Sales Order ID
    public Id salesOrderId {
        get {
            if (currentRecord != null) {
                if (currentRecord.Purchase_Order__r != null && currentRecord.Purchase_Order__r.varcpq__Sales_Order__c != null) {
                    return currentRecord.Purchase_Order__r.varcpq__Sales_Order__c;
                }
            }
            return null;
        }
    }
    
    // Get Sales Order details
    public varcpq__Sales_Order__c salesOrder {
        get {
            if (salesOrder == null && salesOrderId != null) {
                List<varcpq__Sales_Order__c> orders = [
                    SELECT Id, Name, varcpq__SO_Number__c
                    FROM varcpq__Sales_Order__c
                    WHERE Id = :salesOrderId
                    LIMIT 1
                ];
                if (!orders.isEmpty()) {
                    salesOrder = orders[0];
                }
            }
            return salesOrder;
        }
        set;
    }
    
    // Wrapper class to hold record with tracking URL
    public class ShipmentWrapper {
        public Shipment_Tracking__c record { get; set; }
        public String trackingUrl { get; set; }
        
        public ShipmentWrapper(Shipment_Tracking__c rec) {
            this.record = rec;
            this.trackingUrl = generateTrackingUrl(rec.Shipping_Method__c, rec.Tracking_Number__c);
        }
        
        private String generateTrackingUrl(String shippingMethod, String trackingNumber) {
            if (String.isBlank(trackingNumber)) {
                return null;
            }
            
            String method = shippingMethod != null ? shippingMethod.toLowerCase() : '';
            //https://clutchsol--clutchuat.sandbox.lightning.force.com/lightning/r/Shipment_Tracking__c/a3Fdz000000L9JdEAK/view#/
            // FedEx
            if (method.contains('fedex')) {
                return 'https://www.fedex.com/fedextrack/?trknbr=' + trackingNumber;
            }
            // UPS
            else if (method.contains('ups')) {
                return 'https://www.ups.com/track?tracknum=' + trackingNumber;
            }
            // USPS
            else if (method.contains('usps')) {
                return 'https://tools.usps.com/go/TrackConfirmAction?tLabels=' + trackingNumber;
            }
            // DHL
            else if (method.contains('dhl')) {
                return 'https://www.dhl.com/en/express/tracking.html?AWB=' + trackingNumber;
            }
            // Default - no URL
            return null;
        }
    }
    
    // Get ALL Shipment Tracking records wrapped with tracking URL
    public List<ShipmentWrapper> allShipmentRecords {
        get {
            if (allShipmentRecords == null && salesOrderId != null) {
                allShipmentRecords = new List<ShipmentWrapper>();
                List<Shipment_Tracking__c> records = [
                    SELECT Id, Name, Part_Number__c, Shipping_Method__c, 
                           Tracking_Number__c, Ship_Date__c, Serial_Numbers__c,
                           CreatedBy.Name, CreatedDate
                    FROM Shipment_Tracking__c
                    WHERE Purchase_Order__r.varcpq__Sales_Order__c = :salesOrderId
                       OR Asset__r.varcpq__Sales_Order__c = :salesOrderId
                       OR Asset__r.Parent.varcpq__Sales_Order__c = :salesOrderId
                    ORDER BY CreatedDate DESC
                ];
                for (Shipment_Tracking__c rec : records) {
                    allShipmentRecords.add(new ShipmentWrapper(rec));
                }
            }
            return allShipmentRecords;
        }
        set;
    }
    
    // Record count
    public Integer recordCount {
        get {
            return allShipmentRecords != null ? allShipmentRecords.size() : 0;
        }
    }
}