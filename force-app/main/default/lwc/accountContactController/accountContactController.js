import { LightningElement, api, wire } from 'lwc';
import getContactsByAccountId from '@salesforce/apex/AccountContactController.getContactsByAccountId';

export default class ExportContactsToCsv extends LightningElement {
    @api recordId; // Account Id automatically passed when used on Account Record Page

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
                this.showToast('Error', error.body.message, 'error');
            });
    }

    downloadCSVFile(contacts) {
        let csvString = this.convertArrayToCSV(contacts);
        let hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        hiddenElement.target = '_self';
        hiddenElement.download = 'RelatedContacts.csv';
        document.body.appendChild(hiddenElement);
        hiddenElement.click();
    }

    convertArrayToCSV(objArray) {
        const columns = ['Id', 'FirstName', 'LastName', 'Email', 'Phone'];
        const header = columns.join(',');
        const rows = objArray.map(c => 
            [c.Id, c.FirstName, c.LastName, c.Email, c.Phone]
                .map(value => `"${value || ''}"`)
                .join(',')
        );
        return [header, ...rows].join('\n');
    }

    showToast(title, message, variant) {
        const evt = new ShowToastEvent({ title, message, variant });
        this.dispatchEvent(evt);
    }
}