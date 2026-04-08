import { LightningElement, wire, track, api } from 'lwc';
import { getPicklistValues } from 'lightning/uiObjectInfoApi';  
import { getObjectInfo } from 'lightning/uiObjectInfoApi';
import CONTACT_OBJECT from '@salesforce/schema/Contact';
import GENDER_IDENTITY_FIELD from '@salesforce/schema/Contact.GenderIdentity';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import saveMultipleContacts from '@salesforce/apex/addMultipleContactsController.saveMultipleContacts';

export default class AddMultipleContacts extends LightningElement {
    @api recordId;
    @track contacts = [];

    @wire(getObjectInfo, { objectApiName: CONTACT_OBJECT })
    contactObjectInfo;
    
    @wire(getPicklistValues, {
        recordTypeId: '$contactObjectInfo.data.defaultRecordTypeId',
        fieldApiName: GENDER_IDENTITY_FIELD
    })
    genderPicklistValues;

    get genderOptions() {
        return this.genderPicklistValues?.data?.values || [];
    }

    connectedCallback() {
        this.addNewClickHandler();
    }

    addNewClickHandler() {
        this.contacts.push({
            tempId: Date.now(),
            FirstName: '',
            LastName: '',
            Email: '',
            GenderIdentity: ''
        });
    }

    deleteClickHandler(event) {
    if (this.contacts.length == 1) {
        this.showToast('You cannot delete last contact.');
        return;
    }
    let tempId = event.target?.dataset.tempId;
    this.contacts = this.contacts.filter(a => a.tempId != tempId);
   }

   showToast(message, title = 'Error', variant = 'error') {
    const event = new ShowToastEvent({
        title,
        message,
        variant
    });
    this.dispatchEvent(event);
  }

    elementChangeHandler(event) {
        const tempId = event.target.dataset.tempId;
        const contactRow = this.contacts.find(contact => contact.tempId == tempId);
        if (contactRow) {
            contactRow[event.target.name] = event.target.value;
        }
    }

    genderChangeHandler(event) {
        const tempId = event.target.dataset.tempId;
        const contactRow = this.contacts.find(contact => contact.tempId == tempId);
        if (contactRow) {
            contactRow.GenderIdentity = event.target.value;
        }
    }

    async handleClick() {
        let isValid = true;
        this.contacts.forEach(contact => {
            if (!contact.FirstName || !contact.LastName || !contact.Email) {
                isValid = false;
            }
        });

        if (!isValid) {
            this.showToast('Please fill all required fields for all contacts.');
            return;
        }

        // Add AccountId (recordId) to each contact
        const contactsToInsert = this.contacts.map(contact => ({
            FirstName: contact.FirstName,
            LastName: contact.LastName,
            Email: contact.Email,
            GenderIdentity: contact.GenderIdentity,
            AccountId: this.recordId
        }));

        try {
            const result = await saveMultipleContacts({ contacts: contactsToInsert });
            if (result.isSuccess) {
                this.showToast('Contacts inserted successfully!', 'Success', 'success');
                this.contacts = [];
                this.addNewClickHandler();
            } else {
                this.showToast(result.message || 'Something went wrong.');
            }
        } catch (error) {
            this.showToast(error.body?.message || 'Server error occurred.');
        }
    }
}