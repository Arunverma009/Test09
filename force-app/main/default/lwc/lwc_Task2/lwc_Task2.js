import { LightningElement, track } from 'lwc';
import InsertAccount from '@salesforce/apex/AccountHandlerApex.insertAccount';
export default class Lwc_Task2 extends LightningElement {
     @track accountData = {};
    

     handleInputChange(event) {
        const field = event.target.name; // Get the field name
        const value = event.target.value; // Get the new value

        // Update the accountData object in a way that triggers reactivity
        this.accountData = { ...this.accountData, [field]: value };

    }
    
    async handleSubmit() {
        console.log('accountData: ', JSON.stringify(this.accountData)); // Log the updated accountData
        const result = await InsertAccount({accountDataString: JSON.stringify(this.accountData)})
        console.log('result: ', JSON.stringify(result));
        
    }
}