/*
 ******************************************************
 * @Name of the LWC: : accountList.js
 * @description      : Component used for Account
 * @Author           : Arun Kumar
 * @Created Date     : 30-01-2025
 ******************************************************
 */
import { LightningElement, track,api} from 'lwc';
import { NavigationMixin } from 'lightning/navigation';
import { FlowNavigationNextEvent } from 'lightning/flowSupport';
import getPaginatedAccounts from '@salesforce/apex/AccountOpportunityController.getPaginatedAccounts';
import getTotalAccountsCount from '@salesforce/apex/AccountOpportunityController.getTotalAccountsCount';

const PAGE_SIZE = 5;
const COLUMNS = [
    { label: 'Account Name', fieldName: 'Name', type: 'text', 
        cellAttributes: { class: 'slds-text-link', alignment: 'left' } 
    },
    { label: 'Industry', fieldName: 'Industry', type: 'text' },
    { label: 'Phone', fieldName: 'Phone', type: 'phone' },
    { label: 'Rating', fieldName: 'Rating', type: 'text' },
    { label: 'Email', fieldName: 'Email', type: 'text' },
    {
        label: 'Action',
        type: 'button-icon',
        typeAttributes: {
            iconName: 'utility:right',
            name: 'navigate',
            variant: 'border-filled',
            alternativeText: 'Go to Page'
        }
    }
];

export default class AccountList extends NavigationMixin(LightningElement) {

    @api selectedAccountId;
    @track accounts = [];
    @track totalRecords = 0;
    @track pageNumber = 1;
    @track totalPages = 1;
    columns = COLUMNS;
    pageRef;

    connectedCallback() {
        this.loadAccounts();
    }

    loadAccounts() {
        getTotalAccountsCount()
            .then(count => {
                this.totalRecords = count;
                this.totalPages = Math.ceil(count / PAGE_SIZE);
            });

        getPaginatedAccounts({ pageNumber: this.pageNumber, pageSize: PAGE_SIZE })
            .then(result => {
                this.accounts = result;
            })
            .catch(error => {
                console.error('Error fetching accounts:', error);
            });
    }
        // handleRowAction(event) {
        //     try {
        //         const actionName = event.detail.action.name;
        //        const row = event.detail.row;
        //       if (actionName === 'navigate') {
        //     this.selectedAccountId = row.Id;
        //     console.log('selectedAccountId'+this.selectedAccountId);
        //     this.dispatchEvent(new FlowAttributeChangeEvent('selectedAccountId',this.selectedAccountId))
        //     console.log('selectedAccountId'+this.selectedAccountId);
        //     // const valueChangeEvent = new CustomEvent('valuechange', {
        //     //     detail: { value: this.selectedAccountId }
        //     // });
        //     // this.dispatchEvent(valueChangeEvent);
        //     this.dispatchEvent(new FlowNavigationNextEvent());
        //       }
        // } catch (error) {
        //         console.error('Error handling row action:',error);
        // }
        handleRowAction(event) {
            const actionName = event.detail.action.name;
            const row = event.detail.row;
            if (actionName === 'navigate') {
                this.selectedAccountId = row.Id;
                const valueChangeEvent = new CustomEvent('valuechange', {
                    detail: { value: this.selectedAccountId }
                });
                this.dispatchEvent(valueChangeEvent);
                this.dispatchEvent(new FlowNavigationNextEvent());
            }
        }
        

 
//   //Handle row action
//         handleRowAction(event) {
//         const accountId = event.detail.row.Id;
//         console.log('accountId', JSON.stringify(event.detail.row));
//         // Define PageReference
//         const pageRef = {
//             type: 'standard__webPage',
//             attributes: {
//                 url: `/opportunitylist?c__recordId=${accountId}`
//             }
            
//         };
//         console.log('pageRef', JSON.stringify(pageRef));
//         // Navigate using NavigationMixin
//         this[NavigationMixin.Navigate](pageRef);
//     }
    //     handleRowAction(event){
    //     const accountId = event.detail.row.Id;
    //     console.log('accountId', JSON.stringify(event.detail.row));
    //     this[NavigationMixin.Navigate]({
    //         type: 'comm__namedPage',
    //         attributes: {
    //         name: 'Opportunity__c'
    //         },
    //         state: {
    //             recordId: accountId // Passing the Account Id as a parameter
    //         }
    //   });
    //   this[NavigationMixin.Navigate](pageRef);

    // }
    // // handleRowAction(event) {
    // //     const accountId = event.detail.row.Id;
    // //     console.log('accountId', JSON.stringify(event.detail.row));
    
    // //     // Define PageReference using Object API Name
    // //     const pageRef = {
    // //         type: 'standard__recordRelationshipPage',
    // //         attributes: {
    // //             recordId: accountId,  // Parent record (Account) ID
    // //             objectApiName: 'Opportunity__c', // Child object API Name (standard Opportunity object)
    // //             relationshipApiName: 'Opportunities', // Related list name
    // //             actionName: 'view' // Action to perform (view related list)
    // //         }
    // //     };
    
    // //     console.log('pageRef', JSON.stringify(pageRef));
    
    // //     // Navigate using NavigationMixin
    // //     this[NavigationMixin.Navigate](pageRef);
    // // }
    // handleRowAction(event) {
    //     const accountId = event.detail.row.Id;
    //     console.log('accountId', JSON.stringify(event.detail.row));
    
    //     // Define PageReference using Object API Name
    //     const pageRef = {
    //         type: 'standard__webPage',
    //         attributes: {
    //             objectApiName: 'Opportunity__c', // Custom Object API Name
    //             actionName: 'list' // Open List View
    //         },
    //     };
    
    //     console.log('pageRef', JSON.stringify(pageRef));
    
    //     // Navigate using NavigationMixin
    //     this[NavigationMixin.Navigate](pageRef);
    // }
    
    

   //Handle Next Page
    handleNextPage(){
        if (this.pageNumber < this.totalPages) {
            this.pageNumber++;
            this.loadAccounts();
        }
    }
   //Handle Previous Page
    handlePrevPage() {
        if (this.pageNumber > 1) {
            this.pageNumber--;
            this.loadAccounts();
        } 
    }
    //Handle Next Disabled
    get isNextDisabled() {
        return this.pageNumber >= this.totalPages;
    }
    //Handle Previous Disabled
    get isPrevDisabled() {
        return this.pageNumber <= 1;
    }

}