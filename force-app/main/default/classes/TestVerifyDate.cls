@isTest
public with sharing class TestVerifyDate {
    @isTest
    static void testMethod1(){
        Date d = VerifyDate.CheckDates(System.today(),System.today()+1);
        Date d1 = VerifyDate.CheckDates(System.today(),System.today()+60);
    }
    
}