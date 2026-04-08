trigger ContactChangeEventTrigger on ContactChangeEvent (after insert) {
    if(trigger.isAfter && trigger.isInsert) {
        // Call the handler class to process the change events
        ContactChangeEventHandler.handleContactChangeEvents(trigger.new);
    }

}