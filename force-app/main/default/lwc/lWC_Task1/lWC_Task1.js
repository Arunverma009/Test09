import { LightningElement } from 'lwc';

export default class LWC_Task1 extends LightningElement {
        firstname = '';
        lastname ='';
        email ='';
        phone ='';

        firstName = '';

    handleAll(event)
    {
      const handlerName = event.target.name;
      if(handlerName =='f')
      {
      console.log('first name: ',event.target.value);
      this.firstname = event.target.value;
      }
      if(handlerName =='l')
      {
      console.log('Last name: ',event.target.value);
      this.lastname = event.target.value;
      }
      if(handlerName =='e')
      {
      console.log('email: ',event.target.value);
      this.email = event.target.value;
      }
      if(handlerName =='p')
      console.log('Phone: ',event.target.value);
      this.phone = event.target.value;
      }    
        
    handleClick(event)
    {
   
     console.log(this.firstname);
     console.log(this.lastname);
     console.log(this.email);
     console.log(this.phone); 

     this.firstname ='';
     this.lastname ='';
     this.email ='';
     this.phone ='';
    }
  }