import { LightningElement, api, wire } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getContactsByAccountId from '@salesforce/apex/AccountRelatedContactCSV.getContactsByAccountId';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class ExportRelatedRecords extends NavigationMixin(LightningElement) {
    @api parentId;
    isLoading = true;

    @wire(CurrentPageReference)
    getPageReference(pageRef) {
        if (pageRef && pageRef.state && pageRef.state.c__parentId) {
            this.parentId = pageRef.state.c__parentId;
            console.log('parentId from URL:', this.parentId);

            // Prevent re-run on back navigation
            const sessionKey = `export_done_${this.parentId}`;
            const alreadyExported = sessionStorage.getItem(sessionKey);
            if (!alreadyExported) {
                sessionStorage.setItem(sessionKey, 'true');
                this.exportContacts();
            } else {
                console.log('Skipping export — already done in this session');
                this.isLoading = false;
            }
        }
    }

    async exportContacts() {
        this.isLoading = true;
        try {
            const data = await getContactsByAccountId({ accountId: this.parentId });

            if (data && data.length > 0) {
                this.downloadCSVFile(data);
                this.showToast('Success', 'Contacts exported successfully.', 'success');
            } else {
                this.showToast('Info', 'No related Contacts found.', 'info');
            }
        } catch (error) {
            console.error(error);
            this.showToast('Error', error.body?.message || 'Unknown error', 'error');
        } finally {
            this.isLoading = false;
            setTimeout(() => {
                this.navigateToAccountRecord();
            }, 2000);
        }
    }

    downloadCSVFile(records) {
        const csvString = this.convertToCSV(records);
        const hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        hiddenElement.target = '_self';
        hiddenElement.download = 'RelatedContacts.csv';
        document.body.appendChild(hiddenElement);
        hiddenElement.click();
        document.body.removeChild(hiddenElement);
    }

    convertToCSV(records) {
        if (!records || records.length === 0) return '';
        const columns = Object.keys(records[0]);
        const header = columns.join(',');
        const rows = records.map(row =>
            columns.map(col => `"${(row[col] || '').toString().replace(/"/g, '""')}"`).join(',')
        );
        return [header, ...rows].join('\n');
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }

    navigateToAccountRecord() {
        if (this.parentId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.parentId,
                    objectApiName: 'Account',
                    actionName: 'view'
                }
            });
        }
    }
}