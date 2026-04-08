import { LightningElement, api, track } from 'lwc';
import getRelatedObjects from '@salesforce/apex/AccountContactController.getRelatedObjects';
import getRelatedData from '@salesforce/apex/AccountContactController.getRelatedData';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';

export default class RelatedObjectCSV extends LightningElement {
    @api recordId; // Account Id
    @api objectApiName;
    @track availableObjects = [];
    @track selectedObjects = [];
    @track isLoading = false;

    connectedCallback() {
        console.log('this is Obj Api Name: ', this.objectApiName);
        this.fetchRelatedObjects();
    }

    async fetchRelatedObjects() {
        this.isLoading = true;
        try {
            console.log('this is Obj Api Name: ', this.objectApiName);
            const result = await getRelatedObjects({objectApiName: this.objectApiName});
            this.availableObjects = result.map(obj => ({ label: obj, value: obj }));
        } catch (error) {
            this.showToast('Error', 'Failed to fetch related objects', 'error');
            console.error('Error fetching related objects:', error);
        } finally {
            this.isLoading = false;
        }
    }

    handleObjectChange(event) {
        this.selectedObjects = event.detail.value;
    }

    get isDownloadDisabled() {
        return this.selectedObjects.length === 0;
    }

    async downloadCSV() {
        if (this.selectedObjects.length === 0) {
            this.showToast('Warning', 'Please select at least one object', 'warning');
            return;
        }

        this.isLoading = true;
        try {
            const result = await getRelatedData({ 
                accountId: this.recordId, 
                selectedObjects: this.selectedObjects 
            });

            let downloadCount = 0;
            let objectsWithRecords = [];
            let objectsWithoutRecords = [];
            
            // Download each object as a separate CSV file
            for (const objName of this.selectedObjects) {
                const records = result[objName];
                if (records && records.length > 0) {
                    this.downloadSingleCSV(objName, records);
                    downloadCount++;
                    objectsWithRecords.push(objName);
                    
                    // Add a small delay between downloads to prevent browser blocking
                    await this.delay(300);
                } else {
                    objectsWithoutRecords.push(objName);
                }
            }

            // Show detailed feedback
            if (downloadCount > 0 && objectsWithoutRecords.length > 0) {
                this.showToast(
                    'Partial Success', 
                    `${downloadCount} file(s) downloaded. No records found for: ${objectsWithoutRecords.join(', ')}`, 
                    'warning'
                );
            } else if (downloadCount > 0) {
                this.showToast('Success', `${downloadCount} CSV file(s) downloaded successfully`, 'success');
            } else {
                this.showToast('Info', `No records found for: ${objectsWithoutRecords.join(', ')}`, 'info');
            }
        } catch (error) {
            console.error('Error downloading CSV:', error);
            this.showToast('Error', 'Failed to download CSV files: ' + (error.body?.message || error.message), 'error');
        } finally {
            this.isLoading = false;
        }
    }

    downloadSingleCSV(objectName, records) {
        const csvContent = this.convertToCSV(records);
        const hiddenElement = document.createElement('a');
        hiddenElement.href = 'data:text/csv;charset=utf-8,' + encodeURIComponent(csvContent);
        hiddenElement.target = '_blank';
        hiddenElement.download = `${objectName}_${this.getTimestamp()}.csv`;
        hiddenElement.click();
    }

    convertToCSV(records) {
        if (!records || records.length === 0) return '';
        
        const keys = Object.keys(records[0]);
        const csvRows = [];
        
        // Add header row
        csvRows.push(keys.join(','));
        
        // Add data rows
        for (const rec of records) {
            const values = keys.map(k => {
                let val = rec[k];
                
                // Handle relationship fields (objects)
                if (typeof val === 'object' && val !== null) {
                    val = val.Id || val.Name || JSON.stringify(val);
                }
                
                // Convert to string and handle null/undefined
                val = String(val || '');
                
                // Escape quotes and wrap in quotes
                return `"${val.replace(/"/g, '""')}"`;
            });
            csvRows.push(values.join(','));
        }
        
        return csvRows.join('\n');
    }

    getTimestamp() {
        const now = new Date();
        return now.getFullYear() + 
               String(now.getMonth() + 1).padStart(2, '0') + 
               String(now.getDate()).padStart(2, '0') + '_' +
               String(now.getHours()).padStart(2, '0') + 
               String(now.getMinutes()).padStart(2, '0') + 
               String(now.getSeconds()).padStart(2, '0');
    }

    delay(ms) {
        return new Promise(resolve => setTimeout(resolve, ms));
    }

    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ 
            title, 
            message, 
            variant 
        }));
    }
}