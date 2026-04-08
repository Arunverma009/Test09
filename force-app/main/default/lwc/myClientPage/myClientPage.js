import { LightningElement, track, wire } from 'lwc';
import getAccountRecords from '@salesforce/apex/AccountController.getAccountRecords';

const COLUMNS = [
    { label: 'Entity Name', fieldName: 'Name', type: 'text' },
    { label: 'Account Type', fieldName: 'Type', type: 'text' },
    { label: 'Rating', fieldName: 'Rating', type: 'text' },
    { label: 'Industry', fieldName: 'Industry', type: 'text' },
    {
        label: 'Last Edited',
        fieldName: 'LastModifiedDate',
        type: 'date',
        typeAttributes: { year: 'numeric', month: 'long', day: '2-digit' },
    },
    { label: 'Status', fieldName: 'Status__c', type: 'text' },
    {
        type: 'action',
        typeAttributes: {
            rowActions: [
                { label: 'View Details', name: 'view_details' },
                { label: 'Delete', name: 'delete' },
            ],
        },
    },
];

export default class MyClientPage extends LightningElement {
    @track accounts = [];
    @track filteredAccounts = [];
    @track paginatedAccounts = [];
    @track columns = COLUMNS;
    @track currentPage = 1;
    @track pageSize = 10;
    @track totalItems = 0;
    @track totalPages = 0;

    get allAccounts() {
        return this.accounts.length;
    }

    get inProgress() {
        return this.accounts.filter((item) => item.Status__c === 'In Progress').length;
    }

    get approved() {
        return this.accounts.filter((item) => item.Status__c === 'Approved').length;
    }

    get declined() {
        return this.accounts.filter((item) => item.Status__c === 'Cancelled').length;
    }

    get isFirstPage() {
        return this.currentPage === 1;
    }

    get isLastPage() {
        return this.currentPage === this.totalPages;
    }

    @wire(getAccountRecords)
    wiredAccounts({ error, data }) {
        if (data) {
            this.accounts = data;
            this.filteredAccounts = data;
            this.totalItems = data.length;
            this.totalPages = Math.ceil(this.totalItems / this.pageSize);
        } else if (error) {
            console.error('Error fetching account records:', error);
        }
    }

    get updatePaginatedAccounts() {
        let start = (this.currentPage - 1) * this.pageSize;
        let end = start + this.pageSize;
        return this.filteredAccounts.slice(start, end);
    }

    handleNextPage() {
        if (this.currentPage < this.totalPages) {
            this.currentPage += 1;
        }
    }

    handlePreviousPage() {
        if (this.currentPage > 1) {
            this.currentPage -= 1;
        }
    }

    handleTabChange(event) {
        const selectedTabId = event.target.dataset.id;
        if (selectedTabId === 'allAccounts') {
            this.filteredAccounts = this.accounts;
        } else if (selectedTabId === 'inProgress') {
            this.filteredAccounts = this.accounts.filter((item) => item.Status__c === 'In Progress');
        } else if (selectedTabId === 'approved') {
            this.filteredAccounts = this.accounts.filter((item) => item.Status__c === 'Approved');
        } else if (selectedTabId === 'declined') {
            this.filteredAccounts = this.accounts.filter((item) => item.Status__c === 'Cancelled');
        }
        this.currentPage = 1;
        this.totalItems = this.filteredAccounts.length;
        this.totalPages = Math.ceil(this.totalItems / this.pageSize);
    }

    handleFilter() {
        alert('Filter button clicked! Add custom filter logic here.');
    }

    handleAddApplication() {
        console.log('Add Application clicked');
    }

    // Row Action Handler
    handleRowAction(event) {
        const actionName = event.detail.action.name;
        const row = event.detail.row;
        switch (actionName) {
            case 'view_details':
                this.viewDetails(row);
                break;
            case 'delete':
                this.deleteRow(row);
                break;
            default:
        }
    }

    viewDetails(row) {
        alert(`Viewing details for: ${row.Name}`);
    }

    deleteRow(row) {
        this.accounts = this.accounts.filter((account) => account.Id !== row.Id);
        this.filteredAccounts = this.filteredAccounts.filter((account) => account.Id !== row.Id);
        this.totalItems = this.filteredAccounts.length;
        this.totalPages = Math.ceil(this.totalItems / this.pageSize);
        this.currentPage = Math.min(this.currentPage, this.totalPages);
        alert(`Deleted account: ${row.Name}`);
    }
}