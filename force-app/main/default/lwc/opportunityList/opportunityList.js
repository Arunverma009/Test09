/*
******************************************************
* @Name of the LWC  : opportunityList.js
* @description      : Component used for Opportunity Stage Updation
* @Author           : Arun Kumar
* @Created Date     : 27-01-2025
******************************************************
*/
import { LightningElement, api, track, wire } from 'lwc';
import { NavigationMixin, CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import getOpportunities from '@salesforce/apex/OpportunityController.getOpportunitiesForAccount';
import updateOpportunityStages from '@salesforce/apex/OpportunityController.updateOpportunityStages';
import getPicklistValues from '@salesforce/apex/OpportunityController.getPicklistValues';

// Used for datatable fields to be displayed
const columns = [
    {
        label: 'Opportunity Name',
        fieldName: 'Name',
        type: 'button',
        typeAttributes: {
            label: { fieldName: 'Name' },
            name: 'viewOpportunity',
            variant: 'base',
        },
    },
    { label: 'Stage', fieldName: 'StageName', type: 'text' },
    { label: 'Amount', fieldName: 'Amount', type: 'currency' },
    { label: 'Close Date', fieldName: 'CloseDate', type: 'date' },
];

export default class OpportunityList extends NavigationMixin(LightningElement) {

//Properties
    @api accountId; 
    @track opportunities = [];
    @track paginatedOpportunities = [];
    @track stageOptions = [];
    @track selectedStage = '';
    @track selectedRows = [];
    @track isStageModalOpen = false;
    @track isPromptModalOpen = false;
    @track isEditButtonDisabled = true;
    @track isCheckboxDisabled = false;  // To disable checkboxes after update
    @track isChangeStageButtonDisabled = false;  // To disable Change Stage button after update
    @track error;
    // Pagination Variables
    @track pageNumber = 1;
    pageSize = 5; // Set number of records per page
    @track totalPages = 1;
    col = columns;

    // @wire(CurrentPageReference)
    // getStateParameters(pageRef){
    // if(pageRef){
    //     console.log('accountId: ', JSON.stringify(pageRef.stage?.c__recordId));
    //     this.accountId = pageRef.state?.c__recordId;
    // }
    // }


    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            console.log('accountId: ', JSON.stringify(currentPageReference.state));
            this.recordId = currentPageReference.state?.recordId;
            console.log('Received Account Id:', this.recordId);
        }
    }


//Properties
// @wire(getOpportunities, { accountId: '$recordId' })
// wiredOpportunities({ error, data }) {
//     if (data) {
//         this.opportunities = data;
//         this.error = undefined;
//     } else if (error) {
//         this.error = error;
//         this.opportunities = [];
//     }
// }    
// Getting the records from the apex.
    connectedCallback() {        
        getPicklistValues()
            .then((data) => {
                this.stageOptions = data.map((stage) => ({ label: stage, value: stage }));
            })
            .catch((error) => {
                this.error = error.body.message;
            });

        getOpportunities({ accountId: this.accountId })
            .then((data) => {
                this.opportunities = data;
                this.totalPages = Math.ceil(this.opportunities.length / this.pageSize);
                this.updatePaginatedOpportunities();
                this.error = undefined;
            })
            .catch((error) => {
                this.error = error;
                this.opportunities = [];
            });
    }
//Update Pagination
    updatePaginatedOpportunities() {
        const start = (this.pageNumber - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.paginatedOpportunities = this.opportunities.slice(start, end);
    }
//Handle Previous Page
    handlePrevPage() {
        
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.updatePaginatedOpportunities();
        }
    }
//Handle Next Page
    handleNextPage() {
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.updatePaginatedOpportunities();
        }
    }
// Navigating to the opportunity record in new window
    handleRowAction(event) {
        const opportunityId = event.detail.row.Id;
        this[NavigationMixin.GenerateUrl]({
            type: 'standard__recordPage',
            attributes: {
                recordId: opportunityId,
                objectApiName: 'Opportunity',
                actionName: 'view',
            },
        }).then((url) => {
            window.open(url, '_blank');
        });
    }
// Check whether the opportunity record is checked 
    handleRowSelection(event) {
        this.selectedRows = event.detail.selectedRows;
        this.isEditButtonDisabled = this.selectedRows.length === 0;
    }
// Open the Modal
    openEditStageModal() {
        this.isStageModalOpen = true;
    }
//Close the Modal
    closeModal() {
        this.isStageModalOpen = false;
        this.isPromptModalOpen = false;
        this.selectedStage = '';
    }
// Handling the selected stage
    handleStageChange(event) {
        this.selectedStage = event.detail.value;
    }
// Showing the prompt for conformation
    showPromptModal() {
        if (!this.selectedStage) {
            alert('Please select a stage.');
            return;
        }
        this.isStageModalOpen = false;
        this.isPromptModalOpen = true;
    }
// Updating the opportunity stages.
    updateStages() {
        const selectedOpportunityIds = this.selectedRows.map((row) => row.Id);
           // Disable the checkboxes and the button during the update
           this.isCheckboxDisabled = true;
           this.isChangeStageButtonDisabled = true;
// Update local opportunities
        updateOpportunityStages({ opportunityIds: selectedOpportunityIds, newStage: this.selectedStage })
            .then(() => {
                this.opportunities = this.opportunities.map((opp) => {
                    if (selectedOpportunityIds.includes(opp.Id)) {
                        return { ...opp, StageName: this.selectedStage };
                    }
                    return opp;
                });

                this.updatePaginatedOpportunities();

                // Clear the selection of rows by unchecking the checkboxes
                const datatable = this.template.querySelector("lightning-datatable");
                datatable.selectedRows = []; // Clears the selected rows
                
                this.closeModal();
        // Show success toast message
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Success',
                message: 'Opportunity stages updated successfully!',
                variant: 'success',
            })
        );
    })
    .catch((error) => {
        this.error = error.body.message;
        // Show error toast message
        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Error',
                message: `Error updating stages: ${error}`,
                variant: 'error',
            })
        );
    })
    .finally(() => {
        // Enable the checkboxes and button again after the update is complete
        this.isCheckboxDisabled = false;
        this.isChangeStageButtonDisabled = false;
    });
}
//Handle Previous Disable
    get isPrevDisabled() {
        return this.pageNumber === 1;
    }
    
//Handle Next  Disable
    get isNextDisabled() {
        return this.pageNumber >= this.totalPages;
    }
}