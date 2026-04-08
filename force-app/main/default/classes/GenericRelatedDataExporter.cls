public with sharing class GenericRelatedDataExporter {
    @AuraEnabled(cacheable = true)
    public static List<Map<String, Object>> getRelatedRecords(Id parentId,String childObjectApiName,String parentFieldApiName) {
        if (parentId == null || String.isBlank(childObjectApiName) || String.isBlank(parentFieldApiName)) {
            throw new AuraHandledException('Parent Id, child object, and parent field are required.');
        }

        // Build dynamic SOQL
        String fieldsToQuery = getAllFields(childObjectApiName);
        String query = 'SELECT ' + fieldsToQuery + ' FROM ' + childObjectApiName + ' WHERE ' + parentFieldApiName + ' = :parentId LIMIT 5000';

        System.debug('Generated Query: ' + query);
        List<SObject> records = Database.query(query);

        List<Map<String, Object>> result = new List<Map<String, Object>>();
        for (SObject rec : records) {
            result.add(rec.getPopulatedFieldsAsMap());
        }

        return result;
    }

    private static String getAllFields(String objectName) {
        Schema.SObjectType sObjType = Schema.getGlobalDescribe().get(objectName);
        if (sObjType == null) throw new AuraHandledException('Invalid object: ' + objectName);

        Schema.DescribeSObjectResult objDescribe = sObjType.getDescribe();
        Map<String, Schema.SObjectField> fieldsMap = objDescribe.fields.getMap();

        List<String> fieldList = new List<String>();

        for (String fieldName : fieldsMap.keySet()) {
            Schema.DescribeFieldResult fieldDescribe = fieldsMap.get(fieldName).getDescribe();
            if (fieldDescribe.isAccessible() && !fieldDescribe.isCalculated()) {
                String fieldApiName = fieldDescribe.getName();
                if (!fieldApiName.endsWith('Address') && !fieldApiName.contains('Address')) {
                    fieldList.add(fieldApiName);
                }
            }
        }

        if (!fieldList.contains('Id')) fieldList.add(0, 'Id');
        return String.join(fieldList, ', ');
    }
}
