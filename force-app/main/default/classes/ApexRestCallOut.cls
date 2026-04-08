public class ApexRestCallOut {
    public static void getUserFromExternalSystem(){
        //Get Users(GET)
        /*Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndpoint('https://reqres.in/api/users');
        req.setHeader('Content-Type','application/json');
        req.setMethod('GET');
        //req.setBody('');
        HttpResponse res = new HttpResponse();
        res=http.send(req);
        System.debug('@response'+res.getBody());*/
        
        //Create Users(POST)
        /*Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndPoint('https://reqres.in/api/users');
        req.setHeader('Content-Type','application/json');
        req.setMethod('POST');
        req.setBody('{"name": "Arun","job": "leader"}');
        HttpResponse res = new HttpResponse();
        res = Http.send(req);
        System.debug('@response'+res.getBody());*/   
        
        //Update User(PUT)
        /*Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndPoint('https://reqres.in/api/users/2');
        req.setHeader('Content-Type','application/json');
        req.setMethod('PUT');
        req.setBody('{"name": "Aman","job": "Trainee"}');
        HttpResponse res = new HttpResponse();
        res = http.send(req);
        System.debug('@response'+res.getBody());*/
        
        //Upsert User(PATCH)
        /*Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndPoint('https://reqres.in/api/users/2');
        req.setHeader('Content-Type','application/json');
        req.setMethod('PATCH');
        req.setBody('{"name": "Ajay","job": "Salesforce Trainee"}');
        HttpResponse res = new HttpResponse();
        res = Http.send(req);
        System.debug('@response'+res.getBody());*/
        
        //Delete User(Delete)
        Http http = new Http();
        HttpRequest req = new HttpRequest();
        req.setEndPoint('https://reqres.in/api/users/2');
        req.setHeader('Content-Type','application/json');
        req.setMethod('DELETE');
        req.setBody('{"name": "Ajay","job": "Salesforce Trainee"}');
        HttpResponse res = new HttpResponse();
        res = http.send(req);
        System.debug('@response'+res.getBody());
        
    }

}