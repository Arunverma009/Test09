import { LightningElement, wire, track} from 'lwc';
import { getListUi } from 'lightning/uiListApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import FIRSTNAME_FIELD from '@salesforce/schema/Contact.FirstName';
import LASTNAME_FIELD from '@salesforce/schema/Contact.LastName';
import EMAIL_FIELD from '@salesforce/schema/Contact.Email';

const fields = [FIRSTNAME_FIELD, LASTNAME_FIELD, EMAIL_FIELD];

export default class ContactList extends LightningElement {
    @track contacts = [];
    columns = [
        { label: 'First Name', fieldName: 'FirstName' },
        { label: 'Last Name', fieldName: 'LastName' },
        { label: 'Email', fieldName: 'Email' }
    ];
    @wire(getListUi, {
        objectApiName: CONTACT_OBJECT,
        listViewApiName: 'AllContacts',
        fields: [FIRSTNAME_FIELD, LASTNAME_FIELD, EMAIL_FIELD]
    })
    wiredContacts({ error, data }) {
        if (data) {
            this.contacts = data.records.records.map(record => ({
                Id: record.id,
                FirstName: record.fields.FirstName.value,
                LastName: record.fields.LastName.value,
                Email: record.fields.Email.value
            }));
        } else if (error) {
            console.error('Error fetching contacts:', error);
        }
    }
}