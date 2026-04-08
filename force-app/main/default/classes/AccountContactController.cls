public with sharing class AccountContactController {
    @AuraEnabled(cacheable=true)
    public static List<String> getRelatedObjects() {
        List<String> relatedObjects = new List<String>();
        Schema.DescribeSObjectResult accountDescribe = Account.SObjectType.getDescribe();

        for (Schema.ChildRelationship rel : accountDescribe.getChildRelationships()) {
            Schema.SObjectType childType = rel.getChildSObject();
            if (childType == null || rel.getField() == null) continue;

            String childName = childType.getDescribe().getName();

            // ⚙️ Filter out system or managed package objects to avoid overload
            if (!childName.startsWith('00') && 
                !childName.contains('__History') &&
                !childName.contains('__Tag') &&
                !childName.contains('__Share') &&
                !childName.contains('Feed') &&
                !childName.contains('ChangeEvent') &&
                !childName.contains('Event') &&
                !childName.contains('Vote') &&
                !childName.contains('View') &&
                !childName.contains('Metric') &&
                !childName.contains('Usage') &&
                !childName.contains('Share') &&
                !childName.contains('RecordType')) {

                relatedObjects.add(childName);
            }
        }

        relatedObjects.sort();
        return relatedObjects;
    }

    @AuraEnabled
    public static Map<String, List<SObject>> getRelatedData(Id accountId, List<String> selectedObjects) {
        if (accountId == null || selectedObjects.isEmpty()) return new Map<String, List<SObject>>();

        Map<String, List<SObject>> dataMap = new Map<String, List<SObject>>();

        for (String objName : selectedObjects) {
            try {
                Schema.SObjectType sObjType = Schema.getGlobalDescribe().get(objName);
                if (sObjType == null) continue;

                String relationshipField = null;
                for (Schema.ChildRelationship rel : Account.SObjectType.getDescribe().getChildRelationships()) {
                    if (rel.getChildSObject() == sObjType && rel.getField() != null) {
                        relationshipField = rel.getField().getDescribe().getName();
                        break;
                    }
                }

                if (relationshipField != null) {
                    String query = 'SELECT Id, Name FROM ' + objName + ' WHERE ' + relationshipField + ' = :accountId LIMIT 100';
                    List<SObject> records = Database.query(query);
                    dataMap.put(objName, records);
                }
            } catch (Exception e) {
                System.debug('⚠️ Error fetching records for ' + objName + ': ' + e.getMessage());
            }
        }

        return dataMap;
    }
}