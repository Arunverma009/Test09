public class Quoteproducttypevalidator {
    
    @AuraEnabled
    public static Boolean hasBlankProductType(Id quoteId){
        try {
            List<QuoteLineItem> quoteLineItems = [
                SELECT Id, Product2Id, Product2.varcpq__Product_Type__c
                FROM QuoteLineItem 
                WHERE QuoteId = :quoteId
                LIMIT 1000
            ];
            
            for (QuoteLineItem item : quoteLineItems) {
                if (item.Product2 != null && String.isBlank(item.Product2.varcpq__Product_Type__c)) {
                    return true;
                }
            }
            return false;
        } catch (Exception e) {
            throw new AuraHandledException('Error checking product type: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static List<QuoteLineItemWrapper> getQuoteLineItems(Id quoteId){
        try {
            List<QuoteLineItem> quoteLineItems = [
                SELECT Id, Product2Id, Product2.Name, Product2.varcpq__Product_Type__c, Quantity, UnitPrice
                FROM QuoteLineItem 
                WHERE QuoteId = :quoteId
                ORDER BY CreatedDate ASC
            ];
            
            List<QuoteLineItemWrapper> wrapperList = new List<QuoteLineItemWrapper>();
            for (QuoteLineItem item : quoteLineItems) {
                wrapperList.add(new QuoteLineItemWrapper(item));
            }
            return wrapperList;
        } catch (Exception e) {
            throw new AuraHandledException('Error fetching quote line items: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void bulkUpdateToHardware(Id quoteId){
        try {
            List<QuoteLineItem> quoteLineItems = [
                SELECT Id, Product2Id
                FROM QuoteLineItem 
                WHERE QuoteId = :quoteId
            ];
            
            Set<Id> productIds = new Set<Id>();
            for (QuoteLineItem item : quoteLineItems) {
                if (item.Product2Id != null) {
                    productIds.add(item.Product2Id);
                }
            }
            
            if (!productIds.isEmpty()) {
                List<Product2> productsToUpdate = [
                    SELECT Id FROM Product2 WHERE Id IN :productIds
                ];
                
                for (Product2 product : productsToUpdate) {
                    product.varcpq__Product_Type__c = 'Hardware';
                }
                
                update productsToUpdate;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error updating product types: ' + e.getMessage());
        }
    }
    
    @AuraEnabled
    public static void updateQuoteLineItemProductTypes(Id quoteId, List<Map<String, String>> lineItemUpdates){
        try {
            List<QuoteLineItem> quoteLineItems = [
                SELECT Id, Product2Id FROM QuoteLineItem WHERE QuoteId = :quoteId
            ];
            
            Map<Id, String> productTypeMap = new Map<Id, String>();
            Map<Id, Id> lineItemToProductMap = new Map<Id, Id>();
            
            for (QuoteLineItem item : quoteLineItems) {
                if (item.Product2Id != null) {
                    lineItemToProductMap.put(item.Id, item.Product2Id);
                }
            }
            
            for (Map<String, String> updateMap : lineItemUpdates) {
                String lineItemId = updateMap.get('id');
                String productType = updateMap.get('productType');
                
                if (lineItemToProductMap.containsKey(lineItemId)) {
                    Id productId = lineItemToProductMap.get(lineItemId);
                    productTypeMap.put(productId, productType);
                }
            }
            
            if (!productTypeMap.isEmpty()) {
                List<Product2> productsToUpdate = [
                    SELECT Id FROM Product2 WHERE Id IN :productTypeMap.keySet()
                ];
                
                for (Product2 product : productsToUpdate) {
                    if (productTypeMap.containsKey(product.Id)) {
                        product.varcpq__Product_Type__c = productTypeMap.get(product.Id);
                    }
                }
                
                update productsToUpdate;
            }
        } catch (Exception e) {
            throw new AuraHandledException('Error updating line items: ' + e.getMessage());
        }
    }
    
    public class QuoteLineItemWrapper {
        @AuraEnabled public String id;
        @AuraEnabled public String productId;
        @AuraEnabled public String description;
        @AuraEnabled public String productType;
        @AuraEnabled public Decimal quantity;
        @AuraEnabled public Decimal unitPrice;
        
        public QuoteLineItemWrapper(QuoteLineItem item) {
            this.id = item.Id;
            this.productId = item.Product2Id;
            this.description = item.Product2 != null ? item.Product2.Name : 'Unknown Product';
            this.productType = item.Product2 != null ? item.Product2.varcpq__Product_Type__c : null;
            this.quantity = item.Quantity;
            this.unitPrice = item.UnitPrice;
        }
    }
}