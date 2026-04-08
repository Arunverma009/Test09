@RestResource(urlMapping='/LeadService/*')
global class LeadRestService {
    @httpget
    global static list<Lead> getLeadInfo(){ 
        
        RestRequest req = RestContext.request;
        RestResponse res = RestContext.Response;
        system.debug('req.requestURI'+req.requestURI);
        String requestURI = req.requestURI;
        String leadName = '%'+requestURI.substring(requestURI.lastIndexOf('=')+1)+'%';
        System.debug('leadName'+leadName);
        list<Lead> leadList = [Select Id,Name,Email,Phone,Company from Lead where Name like :leadName];
        return leadList;
    }
    @HttpPost
    global static string newLead(string fname,string lname,string email,string cname,string phone){  
        string Response;
        try{
            RestRequest req = RestContext.request;
            RestResponse res = RestContext.response;
            Lead newLead = new Lead();
            newLead.FirstName = fname;
            newLead.LastName = lname;
            newLead.Email = email;
            newLead.Company = cname;
            newLead.Phone =phone;
            insert newLead;
            response ='Lead Created Successfully with leadId'+newLead.Id;
        }
        catch(exception e)
        {
            response = 'Exception occured while creation of new Lead'+e.getMessage();
        }
        return response;  
    }
    
    @HttpPatch
    global static String updateLead(String newEmail) {
        String response;
        
        try {
            RestRequest req = RestContext.request;
            String requestURI = req.requestURI;
            String leadId = requestURI.substring(requestURI.lastIndexOf('=') + 1);
            
            Lead existingLead = [SELECT Id, Email FROM Lead WHERE Id = :leadId];
            
            if (existingLead != null && existingLead.Email != newEmail) {
                existingLead.Email = newEmail;
                update existingLead;
                response = 'Lead email updated successfully for Id: ' + leadId;
            } else {
                response = 'Lead is already having the same email.';
            }
        } catch (Exception e) {
            response = 'Error occurred while updating lead: ' + e.getMessage();
        }
        
        return response;
    }
    
    
    @HttpDelete
    global static String deleteLead() {
        String response;
        Integer count = 0;
        
        try {
            RestRequest req = RestContext.request;
            RestResponse res = RestContext.response;
            
            String requestURI = req.requestURI;
            String leadName =  '%'+ requestURI.substring(requestURI.lastIndexOf('=') + 1)+'%';
            System.debug('leadName: ' + leadName);
            
            List<Lead> leadList = [
                SELECT Id, Name, Email, Phone, Company
                FROM Lead
                WHERE Name LIKE :leadName
            ];
            
            if (leadList != null && !leadList.isEmpty()) {
                count = leadList.size();
                delete leadList;
                response = 'Lead record(s) deleted successfully. Count: ' + count;
            } else {
                response = 'No lead records found for deletion with name like: ' + leadName;
            }
            
        } catch (Exception e) {
            response = 'Exception occurred during the deletion of records: ' + e.getMessage();
        }
        
        return response;
    }
    
}