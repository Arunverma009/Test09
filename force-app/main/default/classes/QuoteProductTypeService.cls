public with sharing class QuoteProductTypeService {
 
    // Wrapper for UI
    public class ProductWrapper {
        @AuraEnabled public Id productId;
        @AuraEnabled public String productName;
        @AuraEnabled public String productType;
    }
 
    // Check if any Product Type is blank
    @AuraEnabled(cacheable=true)
    public static Boolean hasBlankProductType(Id quoteId) {
        Integer countProducts = [
            SELECT COUNT()
            FROM QuoteLineItem
            WHERE QuoteId = :quoteId
            AND PricebookEntry.Product2.varcpq__Product_Type__c = NULL
        ];
        return countProducts > 0;
    }
 
    // YES path
    @AuraEnabled
    public static void setAllToHardware(Id quoteId) {
 
        Set<Id> productIds = new Set<Id>();
 
        for (QuoteLineItem qli : [
            SELECT PricebookEntry.Product2Id
            FROM QuoteLineItem
            WHERE QuoteId = :quoteId
            AND PricebookEntry.Product2.varcpq__Product_Type__c = NULL
        ]) {
            productIds.add(qli.PricebookEntry.Product2Id);
        }
 
        if (productIds.isEmpty()) return;
 
        List<Product2> products = [
            SELECT Id, varcpq__Product_Type__c
            FROM Product2
            WHERE Id IN :productIds
        ];
 
        for (Product2 p : products) {
            p.varcpq__Product_Type__c = 'Hardware';
        }
 
        update products;
    }
 
    // NO path – Get products for manual selection
    @AuraEnabled(cacheable=true)
    public static List<ProductWrapper> getProductsForManualUpdate(Id quoteId) {
 
        Map<Id, ProductWrapper> productMap = new Map<Id, ProductWrapper>();
 
        for (QuoteLineItem qli : [
            SELECT PricebookEntry.Product2Id,
                   PricebookEntry.Product2.Name,
                   PricebookEntry.Product2.varcpq__Product_Type__c
            FROM QuoteLineItem
            WHERE QuoteId = :quoteId
            AND PricebookEntry.Product2.varcpq__Product_Type__c = NULL
        ]) {
            if (!productMap.containsKey(qli.PricebookEntry.Product2Id)) {
                ProductWrapper pw = new ProductWrapper();
                pw.productId = qli.PricebookEntry.Product2Id;
                pw.productName = qli.PricebookEntry.Product2.Name;
                pw.productType = null;
                productMap.put(pw.productId, pw);
            }
        }
 
        return productMap.values();
    }
 
    // Save manual selections - Updated to handle Map structure
    @AuraEnabled
    public static void updateProductTypes(List<Map<String, Object>> products) {
       
        try {
            List<Product2> updateList = new List<Product2>();
           
            System.debug('===== UPDATE PRODUCT TYPES START =====');
            System.debug('Number of products received: ' + products.size());
           
            for (Map<String, Object> productMap : products) {
                String productId = (String) productMap.get('productId');
                String productType = (String) productMap.get('productType');
               
                System.debug('Processing - ProductId: ' + productId + ', ProductType: ' + productType);
               
                if (String.isNotBlank(productType) && String.isNotBlank(productId)) {
                    updateList.add(new Product2(
                        Id = productId,
                        varcpq__Product_Type__c = productType
                    ));
                }
            }
           
            if (!updateList.isEmpty()) {
                update updateList;
                System.debug('Successfully updated ' + updateList.size() + ' products');
            } else {
                System.debug('WARNING: No products to update');
            }
           
            System.debug('===== UPDATE PRODUCT TYPES END =====');
           
        } catch (Exception e) {
            System.debug('ERROR in updateProductTypes: ' + e.getMessage());
            System.debug('Stack trace: ' + e.getStackTraceString());
            throw new AuraHandledException('Error updating product types: ' + e.getMessage());
        }
    }
 
    // Get Product Type picklist values dynamically
    @AuraEnabled(cacheable=true)
    public static List<String> getProductTypePicklist() {
        List<String> values = new List<String>();
 
        Schema.DescribeFieldResult fieldResult =
            Product2.varcpq__Product_Type__c.getDescribe();
 
        for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
            if (entry.isActive()) {
                values.add(entry.getValue());
            }
        }
 
        return values;
    }

    // Validate status change - Check for blank product types
    @AuraEnabled
    public static Map<String, Object> validateStatusChange(Id quoteId, String newStatus) {
        Map<String, Object> result = new Map<String, Object>();
        
        try {
            // Get current status
            Quote quote = [
                SELECT Id, Status
                FROM Quote
                WHERE Id = :quoteId
            ];
            
            String currentStatus = quote.Status;
            
            // Check if status is actually changing
            if (currentStatus == newStatus) {
                result.put('canChange', true);
                result.put('hasBlankProducts', false);
                result.put('message', 'Status unchanged');
                return result;
            }
            
            // Check for blank product types
            Boolean hasBlank = hasBlankProductType(quoteId);
            
            result.put('canChange', !hasBlank);
            result.put('hasBlankProducts', hasBlank);
            result.put('currentStatus', currentStatus);
            result.put('newStatus', newStatus);
            
            if (hasBlank) {
                result.put('message', 'Please complete all product types before changing status');
            } else {
                result.put('message', 'Status change allowed');
            }
            
            return result;
            
        } catch (Exception e) {
            System.debug('ERROR in validateStatusChange: ' + e.getMessage());
            result.put('canChange', false);
            result.put('error', e.getMessage());
            return result;
        }
    }
@AuraEnabled
public static void submitForApproval(Id quoteId) {
    try {
        // Create approval request
        Approval.ProcessSubmitRequest req = new Approval.ProcessSubmitRequest();
        req.setObjectId(quoteId);
        req.setSubmitterId(UserInfo.getUserId());
       
        // Submit for approval
        Approval.ProcessResult result = Approval.process(req);
       
        if (!result.isSuccess()) {
            throw new AuraHandledException('Approval submission failed: ' + result.getErrors()[0].getMessage());
        }
    } catch (Exception e) {
        throw new AuraHandledException('Error submitting for approval: ' + e.getMessage());
    }
}
    // Called from trigger - Validate before status update
    public static void validateQuoteStatusChange(List<Quote> newQuotes, Map<Id, Quote> oldQuotesMap) {
        for (Quote newQuote : newQuotes) {
            Quote oldQuote = oldQuotesMap.get(newQuote.Id);
            
            // Check if status is changing
            if (oldQuote != null && oldQuote.Status != newQuote.Status) {
                System.debug('Status changing from ' + oldQuote.Status + ' to ' + newQuote.Status);
                
                // Check for blank product types
                Boolean hasBlank = hasBlankProductType(newQuote.Id);
                
                if (hasBlank) {
                    System.debug('Blank product types found - blocking status change');
                    newQuote.addError('Cannot change quote status. Please assign Product Types to all products first.');
                }
            }
        }
    }
}