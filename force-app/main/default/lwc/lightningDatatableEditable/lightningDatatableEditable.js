import { LightningElement, track } from 'lwc';
import getAccounts from '@salesforce/apex/AccountFetch.AccountFetchRecords';
import updateAccounts from '@salesforce/apex/AccountFetch.updateAccounts';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

const COLUMNS = [
    { label: 'Account Name', fieldName: 'Name', editable: true },
    { label: 'Phone', fieldName: 'Phone', editable: true },
    { label: 'Type', fieldName: 'Type', editable: true },
    { label: 'Rating', fieldName: 'Rating', editable: true }
];

export default class LightningDatatableEditable extends LightningElement {
    columns = COLUMNS;
    @track data = [];
    draftValues = [];
    selectedRows = [];
    showModal = false;
    disableSubmitButton = true;
    originalData = [];

    // Fetch Accounts when component loads
    connectedCallback() {
        this.fetchAccounts();
    }

    fetchAccounts() {
        getAccounts()
            .then(result => {
                this.data = result;
                this.originalData = JSON.parse(JSON.stringify(result)); // Store original data
            })
            .catch(error => {
                console.error('Error fetching accounts:', error);
                this.showToast('Error', 'Failed to load accounts.', 'error');
            });
    }

    // Capture selected rows
    handleRowSelection(event) {
        this.selectedRows = event.detail.selectedRows.map(row => row.Id);
        this.validateChanges();
    }

    // Capture inline edits and validate changes
    handleCellChange(event) {
        this.draftValues = event.detail.draftValues;
        this.validateChanges();
    }

    // Compare old and new values before enabling Submit button
    validateChanges() {
        if (this.draftValues.length === 0 && this.selectedRows.length === 0) {
            this.disableSubmitButton = true;
            return;
        }

        let hasChanges = false;
        this.draftValues.forEach(draft => {
            let originalRecord = this.originalData.find(record => record.Id === draft.Id);
            if (originalRecord) {
                for (let field in draft) {
                    if (field !== 'Id' && draft[field] !== originalRecord[field]) {
                        hasChanges = true;
                        break;
                    }
                }
            }
        });

        this.disableSubmitButton = !hasChanges;
    }

    // Show confirmation modal
    handleSave() {
        if (!this.disableSubmitButton) {
            this.showModal = true;
        }
    }

    // Confirm update & call Apex
    confirmUpdate() {
        updateAccounts({ accountList: this.draftValues })
            .then(() => {
                this.showToast('Success', 'Records updated successfully!', 'success');
                this.showModal = false;
                this.fetchAccounts();
                this.selectedRows = [];
                this.template.querySelector('lightning-datatable').selectedRows = [];
            })
            .catch(error => {
                console.error('Error updating records', error);
                this.showToast('Error', 'Error updating records!', 'error');
            })
            .finally(() => {
                this.draftValues = [];
                this.disableSubmitButton = true;
            });
    }

    // Cancel update
    cancelUpdate() {
        this.showModal = false;
    }

    // Show Toast Message
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}