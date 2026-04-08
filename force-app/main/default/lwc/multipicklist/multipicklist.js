import { LightningElement,track,wire} from 'lwc';
import getPicklistValues from '@salesforce/apex/MultipicklistHandler.getAccountMultiPicklistValues';
export default class Multipicklist extends LightningElement {
    @track picklistFieldsWithValues = []; // Array to hold the processed picklist values
    @track error;

    @wire(getPicklistValues)
    wiredPicklistValues({ error, data }) {
        if (data) {
            this.processPicklistValues(data);
            this.error = undefined;
        } else if (error) {
            this.error = error.body.message;
            this.picklistFieldsWithValues = [];
        }
    }

    // Process the fetched data into an array that the template can iterate over
    processPicklistValues(data) {
        this.picklistFieldsWithValues = Object.keys(data).map((fieldName) => ({
            fieldName: fieldName,
            options: data[fieldName].map((value) => ({ label: value, value }))
        }));
    }

    handlePicklistChange(event) {
        const fieldName = event.target.name; // Get the field name of the picklist
        const selectedValues = event.detail.value; // Get the selected values
        console.log(`Field: ${fieldName}, Selected Values: ${selectedValues}`);
    }
}