import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getRelatedRecords from '@salesforce/apex/GenericRelatedDataExporter.getRelatedRecords';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class GenericRecordCsvExport extends NavigationMixin (LightningElement) {

    @track isLoading = false;
    recordId;
    relatedObject;
    parentObject;

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            const attributes = currentPageReference.attributes;
            const state = currentPageReference.state;

            // recordId from standard context
            this.recordId = state?.recordId || attributes?.recordId;

            // parent object (like Account)
            this.parentObject = attributes?.objectApiName || 'Account';

            // try to detect related object from URL path (best effort)
            const urlPath = window.location.pathname;
            const match = urlPath.match(/related\/([A-Za-z0-9_]+)/);
            this.relatedObject = match ? match[1] : null;

            console.log('Detected recordId:', this.recordId);
            console.log('Detected parentObject:', this.parentObject);
            console.log('Detected relatedObject:', this.relatedObject);
        }
    }

    async handleDownload() {
        if (!this.recordId) {
            this.showToast('Error', 'Record Id not found. Please open from a record or related list context.', 'error');
            return;
        }

        if (!this.relatedObject) {
            this.showToast('Error', 'Unable to detect related object. Please open from a related list.', 'error');
            return;
        }

        this.isLoading = true;
        try {
            const result = await getRelatedRecords({
                parentId: this.recordId,
                childObjectApiName: this.relatedObject,
                parentFieldApiName: this.parentObject + 'Id'
            });

            if (result && result.length > 0) {
                this.downloadCSVFile(result);
                this.showToast('Success', `${this.relatedObject} records exported successfully.`, 'success');
            } else {
                this.showToast('Info', `No related ${this.relatedObject} records found.`, 'info');
            }
        } catch (error) {
            console.error('Export Error:', error);
            this.showToast('Error', error.body?.message || 'Unexpected error occurred.', 'error');
        } finally {
            this.isLoading = false;
        }
    }

    downloadCSVFile(records) {
        const csvString = this.convertToCSV(records);
        const hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        hiddenElement.target = '_self';
        hiddenElement.download = `${this.relatedObject}_Records.csv`;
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
}