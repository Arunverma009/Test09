global class AccountContactSoapApi {
    
   webservice static String insertAccContactUsingSoap(String CustomerName, Boolean isAccount)
   {
       if(isAccount==true)
       {
         Account acc = new Account();
         acc.name = CustomerName;
         insert acc;
         return acc.Id;
       }
       else{
         Contact con = new Contact();
         con.LastName = CustomerName;
         insert con;
         return con.Id;
       }
   }

}