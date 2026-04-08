import { LightningElement } from 'lwc';
import { createRecord } from 'lightning/uiRecordApi';
//import ACCOUNT_OBJECT from '@salesforce/schema/Account';

export default class ImperativeCreate extends LightningElement {
    name='';
    phone;
    industry='';
    rating;
    fax;
    handleChange(event)
    {
        const uid = event.target.name;
        if(uid =='n')
        {
            this.name = event.target.value;
            console.log('name :'+this.name);
        }
        if(uid =='p')
        {
           this.phone = event.target.value;
           console.log('phone :'+this.phone);
        }
        if(uid =='i')
        {
            this.industry = event.target.value;
            console.log('industry: '+this.industry);
        }
        if(uid=='r')
        {
            this.rating = event.target.value;
            console.log('rating: '+this.name);
        }
    }
    handleSubmit(event)
    {
        console.log('event');
        console.log('Name:'+this.name);
        console.log('Phone:'+this.phone);
        console.log('Industry:'+this.industry);
        console.log('Rating:'+this.rating);

      // step1: capture the fields
      const fields = {'Name':this.name,'Phone':this.phone,'Industry':this.industry,'Rating':this.rating};
      console.log(JSON.stringify(fields));
      // step2 : create Api record with Id
      const recordApi ={apiName:'Account',fields};
      //const recordApi = {apiName:ACCOUNT_OBJECT.objectApiName,fields};
      // step3 : Call Imperation --> createRecord.then().catch()
        createRecord(recordApi).then(response=>{
        alert('Record is created successfully with Account Id:'+response.id);
      }).catch(error=>{
        alert('Record is creation failed:'+error.body.message);
        console.log(error.body);
      });
    }
}