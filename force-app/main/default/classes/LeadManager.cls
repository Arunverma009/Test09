global class LeadManager {
    
    webservice static String createNewlead(String leadfirstName,String leadLastName,String leadCompanyName,String leadEmail,String leadPhone){
        try{
            Lead l = new lead();
            l.FirstName = leadfirstName;
            l.LastName = leadLastName;
            l.Company = leadCompanyName;
            l.Email = leadEmail;
            l.Phone = leadphone;
            insert l;
            return l.Id;
        
            
        }
        catch(exception e)
        {
            return 'Error durng the processing';
        }
        
    }

}