public class ContactField {
    public static void populateDescription(List<Contact> newContacts) {
        for (Contact con : newContacts) {
            if (String.isEmpty(con.Description)) { // Only update if the field is empty
                con.Description = con.FirstName + ' ' + con.LastName;
            }
        }
    }
}