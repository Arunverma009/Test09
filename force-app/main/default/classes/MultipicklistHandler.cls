public with sharing class MultipicklistHandler{
    @AuraEnabled(cacheable=true)
    public static Map<String, List<String>> getAccountMultiPicklistValues() {
        Map<String, List<String>> multiPicklistValuesMap = new Map<String, List<String>>();

        try {
            // Get the field descriptor for the multi-picklist field (example: 'Account.Industry')
            Schema.SObjectType accountType = Schema.getGlobalDescribe().get('Account');
            Schema.DescribeSObjectResult describeSObjectResult = accountType.getDescribe();
            Schema.DescribeFieldResult fieldResult = describeSObjectResult.fields.getMap().get('Industry').getDescribe();

            // Check if the field is a multi-picklist
            if (fieldResult.getType() == Schema.DisplayType.MULTIPICKLIST) {
                List<String> picklistValues = new List<String>();
                for (Schema.PicklistEntry entry : fieldResult.getPicklistValues()) {
                    picklistValues.add(entry.getLabel());
                }
                multiPicklistValuesMap.put('Industry', picklistValues);
            }
        } catch (Exception e) {
            System.debug('Error: ' + e.getMessage());
            throw new AuraHandledException('Error retrieving multi-picklist values');
        }

        return multiPicklistValuesMap;
    }
    
}