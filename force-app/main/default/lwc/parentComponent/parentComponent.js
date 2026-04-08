import { LightningElement } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
export default class ParentComponent extends LightningElement {
    tableData = [
        { id: '1', name: 'John Doe', email: 'john@example.com', age: '20'},
        { id: '2', name: 'Jane Smith', email: 'jane@example.com', age: '30' },
        { id: '3', name: 'Sam Thomas', email: 'sam@example.com', age: '25' },
        { id: '4', name: 'Mark Jenny', email: 'mark@example.com', age: '32' },
        { id: '5', name: 'Kane Will', email: 'kane@example.com', age: '28' },
    ];

    columns = [
        { label: 'Name', fieldName: 'name', editable: true },
        { label: 'Email', fieldName: 'email', editable: true },
        { label: 'Age', fieldName: 'age', editable: true }
    ];

    draftValues = [];
    selectedRows = [];

    async handleSave(event) {
        const updatedFields = event.detail.draftValues;

        // Simulate async operation
        await new Promise(resolve => setTimeout(resolve, 1000));

        // Update tableData
        this.tableData = this.tableData.map(row => {
            const draft = updatedFields.find(item => item.id === row.id);
            return draft ? { ...row, ...draft } : row;
        });

        // Clear drafts
        this.draftValues = [];

        // Set selectedRows to show in child
        this.selectedRows = this.tableData.filter(row =>
            updatedFields.some(draft => draft.id === row.id)
        );
         this.dispatchEvent(
        new ShowToastEvent({
            title: 'Success',
            message: `${this.selectedRows.length} row(s) updated successfully.`,
            variant: 'success'
        })
    );
    }
}