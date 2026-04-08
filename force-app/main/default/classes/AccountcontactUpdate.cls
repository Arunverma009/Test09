public with sharing class AccountcontactUpdate {

    public static void updateContactCountry(
        List<Account> newAccounts,
        Map<Id, Account> oldAccountMap
    ) {

        Map<Id, String> accCountryMap = new Map<Id, String>();

        // 1️⃣ Detect BillingCountry change
        for (Account acc : newAccounts) {
            Account oldAcc = oldAccountMap.get(acc.Id);

            if (acc.BillingCountry != oldAcc.BillingCountry) {
                accCountryMap.put(acc.Id, acc.BillingCountry);
            }
        }

        if (accCountryMap.isEmpty()) {
            return;
        }

        // 2️⃣ Fetch related Contacts
        List<Contact> contactsToUpdate = new List<Contact>();

        for (Contact con : [
            SELECT Id, MailingCountry, AccountId
            FROM Contact
            WHERE AccountId IN :accCountryMap.keySet()
        ]) {
            con.MailingCountry = accCountryMap.get(con.AccountId);
            contactsToUpdate.add(con);
        }

        // 3️⃣ Bulk update Contacts
        if (!contactsToUpdate.isEmpty()) {
            update contactsToUpdate;
        }
    }
}
