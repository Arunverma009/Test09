/*
 ******************************************************
 * @Name of the Class: DynamicQueryUtil.cls
 * @description      : Dynamic SOQL and SOSL Query Utility
 * @Author           : Arun Kumar
 * @Created Date     : 05-02-2025
 ******************************************************
 */

 public with sharing class DynamicQueryUtil {
    public static List<SObject> fetchRecords(String objectName, Map<String, Object> filters) {
        if (String.isEmpty(objectName) || filters == null || filters.isEmpty()) {
            throw new IllegalArgumentException('Invalid input parameters');
        }
        
        String query = 'SELECT Id, Name FROM ' + objectName + ' WHERE ';
        List<String> conditions = new List<String>();
        
        for (String field : filters.keySet()) {
            Object value = filters.get(field);
            if (value instanceof String) {
                conditions.add(field + ' = \' ' + String.escapeSingleQuotes((String) value) + '\'');
                System.debug('conditions'+conditions);
            } else {
                conditions.add(field + ' = ' + value);
                System.debug('conditions'+conditions);
            }
        }
        
        query += String.join(conditions, ' AND ');
        System.debug('Executing Query: ' + query);
        return Database.query(query);
    }
    
    public static List<List<SObject>> searchRecords(String searchTerm, List<String> objectNames) {
        if (String.isEmpty(searchTerm) || objectNames == null || objectNames.isEmpty()) {
            throw new IllegalArgumentException('Invalid input parameters');
        }
        
        List<String> soslStatements = new List<String>();
        for (String objectName : objectNames) {
            soslStatements.add(objectName);
        }
        
        String soslQuery = 'FIND \' ' + String.escapeSingleQuotes(searchTerm) + '*\' IN ALL FIELDS RETURNING ' + String.join(soslStatements, ', ');
        System.debug('Executing SOSL Query: ' + soslQuery);
        return Search.query(soslQuery);
    }
}