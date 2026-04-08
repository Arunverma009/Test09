// Apexify -- Surya -- Ticket #51 -- Generic class that can be used for trigger logic activation/de-activation
public class CheckTriggerActive {

    public static Boolean isActive(String triggerName) {

        TriggerActivation__mdt setting =
            TriggerActivation__mdt.getInstance(triggerName);

        return setting != null && setting.IsActive__c;
    }
}