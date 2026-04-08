public with sharing class AccountRelatedContactCSV {
 @AuraEnabled(cacheable = true)
    public static List<Map<String, Object>> getContactsByAccountId(Id accountId) {
        if (accountId == null) {
            throw new AuraHandledException('Account Id is required');
        }

        String fieldsToQuery = getAllFields('Contact');
        String query = 'SELECT ' + fieldsToQuery + ' FROM Contact WHERE AccountId = :accountId ORDER BY LastName';

        List<SObject> records = Database.query(query);
        List<Map<String, Object>> contactList = new List<Map<String, Object>>();

        for (SObject rec : records) {
            contactList.add(rec.getPopulatedFieldsAsMap());
        }

        return contactList;
    }

    private static String getAllFields(String objectName) {
        Schema.DescribeSObjectResult objDescribe = Schema.getGlobalDescribe().get(objectName).getDescribe();
        Map<String, Schema.SObjectField> fieldsMap = objDescribe.fields.getMap();

        List<String> fieldList = new List<String>();

        for (String fieldName : fieldsMap.keySet()) {
            Schema.DescribeFieldResult fieldDescribe = fieldsMap.get(fieldName).getDescribe();

            // Include field if it's accessible and not problematic
            if (fieldDescribe.isAccessible()) {
                String fieldApiName = fieldDescribe.getName();

                if (!fieldDescribe.isCalculated() && 
                    !fieldApiName.endsWith('Address') &&
                    fieldApiName != 'MailingAddress' &&
                    fieldApiName != 'OtherAddress' &&
                    fieldApiName != 'BillingAddress' &&
                    fieldApiName != 'ShippingAddress') {

                    fieldList.add(fieldApiName);
                }
            }
        }

        // Ensure Id is always first
        if (!fieldList.contains('Id')) {
            fieldList.add(0, 'Id');
        }

        return String.join(fieldList, ', ');
    }
}
