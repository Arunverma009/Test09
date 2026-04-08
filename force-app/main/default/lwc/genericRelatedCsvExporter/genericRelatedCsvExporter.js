import { LightningElement, wire, track } from 'lwc';
import { CurrentPageReference, NavigationMixin } from 'lightning/navigation';
import getRelatedRecords from '@salesforce/apex/GenericRelatedDataExporter.getRelatedRecords';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class GenericRelatedCsvExporter extends NavigationMixin(LightningElement) {
    @track loading = true;
    parentId;
    childObjectApiName;
    parentFieldApiName;
    hasExported = false; // Flag to track if export has been done
    lastExportKey = ''; // Track the unique combination of parameters

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference && currentPageReference.state) {
            console.log('Page State:', currentPageReference.state);
            const newParentId = currentPageReference.state.c__parentId;
            const newChildObjectApiName = currentPageReference.state.c__childObjectApiName;
            const newParentFieldApiName = currentPageReference.state.c__parentFieldApiName;

            // Create a unique key for this export request
            const currentExportKey = `${newParentId}_${newChildObjectApiName}_${newParentFieldApiName}`;

            // Reset hasExported if parameters have changed (new button click)
            if (this.lastExportKey !== currentExportKey) {
                this.hasExported = false;
                this.lastExportKey = currentExportKey;
            }

            this.parentId = newParentId;
            this.childObjectApiName = newChildObjectApiName;
            this.parentFieldApiName = newParentFieldApiName;

            console.log('Parent Id:', this.parentId);
            console.log('Child Object:', this.childObjectApiName);
            console.log('Parent Field:', this.parentFieldApiName);

            // Only export if parameters are valid AND we haven't exported yet
            if (this.parentId && this.childObjectApiName && this.parentFieldApiName && !this.hasExported) {
                this.hasExported = true; // Set flag before export
                this.exportRecords();
            } else if (!this.parentId || !this.childObjectApiName || !this.parentFieldApiName) {
                this.showToast('Error', 'Missing parameters in URL', 'error');
                this.loading = false;
            } else {
                // Already exported, just set loading to false
                this.loading = false;
            }
        }
    }

    async exportRecords() {
        this.loading = true;
        try {
            const result = await getRelatedRecords({
                parentId: this.parentId,
                childObjectApiName: this.childObjectApiName,
                parentFieldApiName: this.parentFieldApiName
            });

            if (result && result.length > 0) {
                this.downloadCSVFile(result);
                this.showToast('Success', `${this.childObjectApiName} records exported successfully.`, 'success');
            } else {
                this.showToast('Info', `No related ${this.childObjectApiName} records found.`, 'info');
            }
        } catch (error) {
            console.error('Error exporting:', error);
            this.showToast('Error', error.body?.message || 'Unknown error occurred.', 'error');
        } finally {
            this.loading = false;
            setTimeout(() => {
                this.navigateBack();
            }, 2000);
        }
    }

    downloadCSVFile(records) {
        const csvString = this.convertToCSV(records);
        const hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURI(csvString);
        hiddenElement.target = '_self';
        hiddenElement.download = `${this.childObjectApiName}_Records.csv`;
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

    navigateBack() {
        if (this.parentId) {
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: this.parentId,
                    objectApiName: 'Account', // Can be dynamic later
                    actionName: 'view'
                }
            });
        }
    }
}