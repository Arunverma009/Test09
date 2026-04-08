public class ContactCreator {
  public  static void createContacts() {
    List<Contact> contactList = new List<Contact>();
    for (Integer i = 0; i < 20; i++) {
            Contact con = new Contact();
            con.FirstName = 'First' + i;
            con.LastName = 'Last' + i;
            con.Email = 'email' + i + '@gmail.com';
            contactList.add(con);
    }
     insert contactList;
  
   }
}