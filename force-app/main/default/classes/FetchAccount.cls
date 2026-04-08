public with sharing class FetchAccount {
    public static void FetchAccount() {
        List<Account> accList=[Select Id, Name,Rating from Account];
        System.debug('Records created by System Admininstrator'+accList);

    }
}