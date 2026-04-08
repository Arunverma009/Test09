@isTest
public class CheckTriggerActiveTest {
     @isTest
    static void quotePdfControllerTest(){
        CheckTriggerActive.isActive('oppCurrencyChangeTrigger');
        CheckTriggerActive.isActive('AP_ShipmentTrigger');
    }

}