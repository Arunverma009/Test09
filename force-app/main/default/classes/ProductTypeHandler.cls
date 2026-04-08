public class ProductTypeHandler {
    
//     // Check if any quote line items have products with blank Product Type
//     @AuraEnabled
//     public static Boolean hasBlankProductType(Id quoteId){
//         // Get all quote line items for this quote
//         List<QuoteLineItem> lineItems = [SELECT Id, Product2.varcpq__Product_Type__c 
//                                          FROM QuoteLineItem 
//                                          WHERE QuoteId = :quoteId];
        
//         // Check if any line item has a blank product type
//         for(QuoteLineItem item : lineItems){
//             if(item.Product2.varcpq__Product_Type__c == null || 
//                item.Product2.varcpq__Product_Type__c == ''){
//                 return true; // Found at least one blank product type
//             }
//         }
        
//         return false; // All product types are assigned
//     }
    
//     // Set all products to Hardware for quote line items
//     @AuraEnabled
//     public static void setAllToHardware(Id quoteId){
//         // Get all quote line items with their product IDs
//         List<QuoteLineItem> lineItems = [SELECT Id, Product2Id 
//                                          FROM QuoteLineItem 
//                                          WHERE QuoteId = :quoteId];
        
//         // Collect unique product IDs
//         Set<Id> productIds = new Set<Id>();
//         for(QuoteLineItem item : lineItems){
//             if(item.Product2Id != null){
//                 productIds.add(item.Product2Id);
//             }
//         }
        
//         // Update all products to Hardware
//         List<Product2> products = [SELECT Id, varcpq__Product_Type__c 
//                                    FROM Product2 
//                                    WHERE Id IN :productIds];
        
//         for(Product2 prod : products){
//             prod.varcpq__Product_Type__c = 'Hardware';
//         }
        
//         if(!products.isEmpty()){
//             update products;
//         }
//     }
    
//     // Get all quote line items with product information for manual selection
//     @AuraEnabled
//     public static List<QuoteLineItemWrapper> getQuoteLineItems(Id quoteId){
//         List<QuoteLineItem> lineItems = [SELECT Id, 
//                                                 Product2Id,
//                                                 Product2.Name, 
//                                                 Product2.varcpq__Product_Type__c, 
//                                                 Quantity, 
//                                                 UnitPrice,
//                                                 LineNumber
//                                          FROM QuoteLineItem 
//                                          WHERE QuoteId = :quoteId 
//                                          ORDER BY LineNumber];
        
//         List<QuoteLineItemWrapper> wrapperList = new List<QuoteLineItemWrapper>();
//         for(QuoteLineItem item : lineItems){
//             QuoteLineItemWrapper wrapper = new QuoteLineItemWrapper();
//             wrapper.lineItemId = item.Id;
//             wrapper.productId = item.Product2Id;
//             wrapper.productName = item.Product2.Name;
//             wrapper.productType = item.Product2.varcpq__Product_Type__c;
//             wrapper.quantity = item.Quantity;
//             wrapper.unitPrice = item.UnitPrice;
//             wrapperList.add(wrapper);
//         }
        
//         return wrapperList;
//     }
    
//     // Validate all quote line items have product types assigned
//     @AuraEnabled
//     public static ValidationResult validateProductTypes(Id quoteId){
//         ValidationResult result = new ValidationResult();
        
//         List<QuoteLineItem> lineItems = [SELECT Id, 
//                                                 Product2Id,
//                                                 Product2.Name, 
//                                                 Product2.varcpq__Product_Type__c
//                                          FROM QuoteLineItem 
//                                          WHERE QuoteId = :quoteId];
        
//         result.totalLineItems = lineItems.size();
//         result.missingProductTypes = 0;
//         result.lineItemsWithoutType = new List<String>();
        
//         for(QuoteLineItem item : lineItems){
//             if(item.Product2.varcpq__Product_Type__c == null || 
//                item.Product2.varcpq__Product_Type__c == ''){
//                 result.missingProductTypes++;
//                 result.lineItemsWithoutType.add(item.Product2.Name);
//             }
//         }
        
//         result.allHaveProductTypes = (result.missingProductTypes == 0);
        
//         return result;
//     }
    
//     // Update product types manually
//     @AuraEnabled
//     public static void updateProductTypes(List<ProductTypeUpdate> updates){
//         // Collect unique product IDs and their new values
//         Map<Id, String> productTypeMap = new Map<Id, String>();
        
//         for(ProductTypeUpdate updateItem : updates){
//             if(updateItem.productId != null && updateItem.productType != null){
//                 productTypeMap.put(updateItem.productId, updateItem.productType);
//             }
//         }
        
//         // Query and update products
//         List<Product2> products = [SELECT Id, varcpq__Product_Type__c 
//                                    FROM Product2 
//                                    WHERE Id IN :productTypeMap.keySet()];
        
//         for(Product2 prod : products){
//             if(productTypeMap.containsKey(prod.Id)){
//                 prod.varcpq__Product_Type__c = productTypeMap.get(prod.Id);
//             }
//         }
        
//         if(!products.isEmpty()){
//             update products;
//         }
//     }
    
//     // Wrapper class for Quote Line Item data
//     public class QuoteLineItemWrapper {
//         @AuraEnabled public String lineItemId;
//         @AuraEnabled public String productId;
//         @AuraEnabled public String productName;
//         @AuraEnabled public String productType;
//         @AuraEnabled public Decimal quantity;
//         @AuraEnabled public Decimal unitPrice;
//     }
    
//     // Class for product type updates
//     public class ProductTypeUpdate {
//         @AuraEnabled public String productId;
//         @AuraEnabled public String productType;
//     }
    
//     // Validation result class
//     public class ValidationResult {
//         @AuraEnabled public Integer totalLineItems;
//         @AuraEnabled public Integer missingProductTypes;
//         @AuraEnabled public Boolean allHaveProductTypes;
//         @AuraEnabled public List<String> lineItemsWithoutType;
//     }
}