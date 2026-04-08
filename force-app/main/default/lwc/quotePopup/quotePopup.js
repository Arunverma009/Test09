import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { RefreshEvent } from 'lightning/refresh';
import { CloseActionScreenEvent } from 'lightning/actions';
import quoteStatusValidator from '@salesforce/apex/quoteStatusWindow.quoteStatusValidator';
import updateStatus from '@salesforce/apex/quoteStatusWindow.updateStatus';
export default class QuotePopup extends LightningElement {
    @track showPopup = false;
    @track quoteId;
    // @wire(CurrentPageReference)
    // getCurrentPage(currPageReference){
    //     console.log('curre' + currPageReference.attributes);
    // }
    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            //console.log('currentPageReference ', currentPageReference);
            //it gets executed before the connected callback and avilable to use
            //console.log('id ' + currentPageReference.attributes.recordId);
            this.quoteId = currentPageReference.attributes.recordId;
        }
    }
    connectedCallback() {
        //console.log('this.quoteId' + this.quoteId)
        this.checkStatus();
    }
    checkStatus() {
        quoteStatusValidator({ quoteId: this.quoteId }).then(result => {
            this.showPopup = result;
            //console.log('showpopup ' + this.showPopup);
        }).catch(error => {
            console.log('error in popup ' + JSON.stringify(error));
        })
    }
    handleNoClick() {
        this.showPopup = false;
    }
    handleYesClick() {
        updateStatus({quoteId:this.quoteId}).then(result=>{        
            this.handleRefresh();
            this.showPopup = false;
        }).catch(error=>{
            console.log('error in popup ' + JSON.stringify(error));
        })
    }
    handleRefresh() {
        eval("$A.get('e.force:refreshView').fire();");
    }
   
}