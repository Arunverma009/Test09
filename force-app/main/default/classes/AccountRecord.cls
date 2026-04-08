public class AccountRecord {
    public static void AccountRecord(List<Account> accList) {
        List<Account> newaccList = new List<Account>();
        if(!accList.isEmpty())
        {
         for(Account acc:accList)
         {
            for(Integer i=0; i<=20;i++)
            {
                acc.Name='TestAccountRecord'+i;
                acc.Phone='99290900890';
                acc.Rating='Hot';
                acc.Industry='Banking';
            }
         }
        }
        if(!newaccList.isEmpty())
        {
            insert newaccList;
        }

    }
}