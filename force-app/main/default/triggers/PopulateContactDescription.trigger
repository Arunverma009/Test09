trigger PopulateContactDescription on Contact (before insert) {
    ContactField.populateDescription(Trigger.new);
}