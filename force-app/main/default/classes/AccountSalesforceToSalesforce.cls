public class AccountSalesforceToSalesforce {
    
    public static void sendAccountSalesforceToSalesforce(List<Account> accList) {
        if (!accList.isEmpty()) {
            System.enqueueJob(new SendAccountsToSecondOrgJob(accList));
        }
    }

    public class SendAccountsToSecondOrgJob implements Queueable, Database.AllowsCallouts {
        private List<Account> accounts;

        public SendAccountsToSecondOrgJob(List<Account> accList) {
            this.accounts = accList;
        }

        public void execute(QueueableContext context) {
            Http http = new Http();

            for (Account acc : accounts) {
                HttpRequest req = new HttpRequest();
                req.setEndpoint('callout:SecondOrgAccess/services/data/v62.0/sobjects/Account/');
                req.setMethod('POST');
                req.setHeader('Content-Type', 'application/json');

                // Only send needed fields
                Map<String, Object> accData = new Map<String, Object>{
                    'Name' => acc.Name,
                    'Phone' => acc.Phone,
                    'Website' => acc.Website
                };
                req.setBody(JSON.serialize(accData));

                try {
                    HttpResponse res = http.send(req);
                    System.debug('@@Sent Account: ' + acc.Name);
                    System.debug('@@Response: ' + res.getStatus() + ' - ' + res.getBody());
                } catch (Exception e) {
                    System.debug('@@Callout Error for Account ' + acc.Name + ': ' + e.getMessage());
                }
            }
        }
    }
}