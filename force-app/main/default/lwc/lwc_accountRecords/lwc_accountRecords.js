import { LightningElement,wire} from 'lwc';
import { getRecord } from 'lightning/uiRecordApi';
import ACCOUNT_OBJECT from '@salesforce/schema/Account';
import NAME_FIELD from '@salesforce/schema/Account.Name';
import PHONE_FIELD from '@salesforce/schema/Account.Phone';
import INDUSTRY_FIELD from '@salesforce/schema/Account.Industry';
import RATING_FIELD from '@salesforce/schema/Account.Rating';

const columns = [
    { label: 'Name', fieldName: 'Name' },
    { label: 'Phone', fieldName: 'Phone' },
    { label: 'Industry', fieldName: 'Industry' },
    { label: 'Annual Revenue', fieldName: 'AnnualRevenue' }
];

export default class Lwc_accountRecords extends LightningElement {
    accounts = [];
    columns = columns;

    @wire(getRecord, { objectApiName: ACCOUNT_OBJECT, fields: [NAME_FIELD, PHONE_FIELD, INDUSTRY_FIELD, RATING_FIELD] })
    wiredAccounts({ error, data }) {
        if (data) {
            this.accounts = data.records.map(record => ({
                Id: record.Id,
                Name: record.fields.Name.value,
                Phone: record.fields.Phone.value,
                Industry: record.fields.Industry.value,
                AnnualRevenue: record.fields.AnnualRevenue.value
            }));
        } else if (error) {
            console.error(error);
        }
    }
}