import { LightningElement,api } from 'lwc';
import getContactsByAccountId from '@salesforce/apex/AccountRelatedContactCSV.getContactsByAccountId';
export default class AccountContactCSVExport extends LightningElement {
     @api recordId;  // Account Id automatically passed when used on Account Record Page

    handleClick() {
        getContactsByAccountId({ accountId: this.recordId })
            .then(data => {
                if (data && data.length > 0) {
                    this.downloadCSVFile(data);
                } else {
                    this.showToast('No Contacts Found', 'This Account has no related Contacts.', 'info');
                }
            }) 
            .catch(error => {
                console.error(error);
                this.showToast('Error', error.body?.message || 'Unknown error', 'error');
            });
    }

    downloadCSVFile(records) {
        const csvString = this.convertToCSV(records);
        const hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        hiddenElement.target = '_self';
        hiddenElement.download = 'RelatedContacts.csv';
        document.body.appendChild(hiddenElement);
        hiddenElement.click();
    }

    convertToCSV(records) {
        if (!records || records.length === 0) return '';

        // Get all field names dynamically from first record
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

}