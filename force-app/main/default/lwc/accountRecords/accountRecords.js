import { LightningElement, wire, api } from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import NAME_FIELD from '@salesforce/schema/Account.Name';
import PHONE_FIELD from '@salesforce/schema/Account.Phone';
import INDUSTRY_FIELD from '@salesforce/schema/Account.Industry';
import RATING_FIELD from '@salesforce/schema/Account.Rating';

const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'Phone', fieldName: 'Phone' },
    { label: 'Industry', fieldName: 'Industry' },
    { label: 'Rating', fieldName: 'Rating' }
];

export default class AccountRecords extends LightningElement {
    @api recordId;  // The recordId will be passed from the parent or the Lightning page.
    accounts = [];  // This should be an array, even if it holds only one account.

    @wire(getRecord, { recordId: '$recordId', fields: [NAME_FIELD, PHONE_FIELD, INDUSTRY_FIELD, RATING_FIELD] })
    wiredAccount({ error, data }) {
        if (data) {
            console.log('data', data);
            this.accounts = [{
                Id: data.id,  // Access the record's Id directly
                Name: data.fields.Name.value,
                Phone: data.fields.Phone.value,
                Industry: data.fields.Industry.value,
                Rating: data.fields.Rating.value
            }];
        } else if (error) {
            console.error(error);
        }
    }

    columns = columns;  // Keeping columns for possible table usage or UI
}