import { LightningElement, track, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import hasBlankProductType from '@salesforce/apex/Quoteproducttypevalidator.hasBlankProductType';
import getQuoteLineItems from '@salesforce/apex/Quoteproducttypevalidator.getQuoteLineItems';
import bulkUpdateToHardware from '@salesforce/apex/Quoteproducttypevalidator.bulkUpdateToHardware';
import updateQuoteLineItemProductTypes from '@salesforce/apex/Quoteproducttypevalidator.updateQuoteLineItemProductTypes';

export default class QuoteProductTypeSelection extends LightningElement {
    @track showInitialPrompt = false;
    @track showProductTypeForm = false;
    @track quoteId;
    @track isLoading = false;
    @track quoteLineItems = [];
    @track validationError = '';

    // Product Type options - customize based on your picklist values
    productTypeOptions = [
        { label: 'Hardware', value: 'Hardware' },
        { label: 'Software', value: 'Software' },
        { label: 'Service', value: 'Service' },
        { label: 'Support', value: 'Support' }
    ];

    @wire(CurrentPageReference)
    getStateParameters(currentPageReference) {
        if (currentPageReference) {
            this.quoteId = currentPageReference.attributes.recordId;
        }
    }

    connectedCallback() {
        this.initializeFlow();
    }

    /**
     * Main initialization flow
     * Checks if quote has blank product types
     * Shows appropriate prompt if needed
     */
    initializeFlow() {
        this.isLoading = true;
        hasBlankProductType({ quoteId: this.quoteId })
            .then(hasBlank => {
                if (hasBlank) {
                    // Show the "Is this Hardware?" prompt
                    this.showInitialPrompt = true;
                } else {
                    // No blank product types, hide and close
                    this.showInitialPrompt = false;
                    // Optional: Show a message that product types are already set
                    this.showInfoMessage('All product types are already assigned.');
                    this.closeComponent();
                }
            })
            .catch(error => {
                this.handleError('Error initializing flow', error);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    /**
     * YES PATH: Bulk update all line items to Hardware
     */
    handleYesClick() {
        this.isLoading = true;
        this.validationError = '';

        bulkUpdateToHardware({ quoteId: this.quoteId })
            .then(() => {
                this.showSuccessMessage('All product types set to Hardware');
                this.closeComponentAndRefresh();
            })
            .catch(error => {
                this.handleError('Error updating to Hardware', error);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    /**
     * NO PATH: Load quote line items for manual selection
     */
    handleNoClick() {
        this.isLoading = true;
        this.validationError = '';

        getQuoteLineItems({ quoteId: this.quoteId })
            .then(lineItems => {
                // Transform the data to include productType property that can be bound
                this.quoteLineItems = lineItems.map(item => ({
                    ...item,
                    productType: item.productType || ''
                }));
                this.showInitialPrompt = false;
                this.showProductTypeForm = true;
            })
            .catch(error => {
                this.handleError('Error loading quote line items', error);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    /**
     * Handle Product Type selection change
     */
    handleProductTypeChange(event) {
        const lineItemId = event.target.name;
        const newProductType = event.detail.value;

        // Update the line item in the array
        const lineItem = this.quoteLineItems.find(item => item.id === lineItemId);
        if (lineItem) {
            lineItem.productType = newProductType;
        }
    }

    /**
     * Submit selected Product Types for all line items
     */
    handleSubmitProductTypes() {
        // Validate that all line items have a product type selected
        const invalidItems = this.quoteLineItems.filter(item => !item.productType);

        if (invalidItems.length > 0) {
            this.validationError = `Please select a Product Type for all ${invalidItems.length} line item(s).`;
            return;
        }

        this.validationError = '';
        this.isLoading = true;

        // Prepare the data for update
        const lineItemUpdates = this.quoteLineItems.map(item => ({
            id: item.id,
            productType: item.productType
        }));

        updateQuoteLineItemProductTypes({
            quoteId: this.quoteId,
            lineItemUpdates: lineItemUpdates
        })
            .then(() => {
                this.showSuccessMessage('Product types updated successfully');
                this.closeComponentAndRefresh();
            })
            .catch(error => {
                this.handleError('Error updating product types', error);
            })
            .finally(() => {
                this.isLoading = false;
            });
    }

    /**
     * Cancel manual selection and return to initial prompt
     */
    handleCancel() {
        this.showProductTypeForm = false;
        this.showInitialPrompt = true;
        this.quoteLineItems = [];
        this.validationError = '';
    }

    /**
     * Close component and refresh the page
     */
    closeComponentAndRefresh() {
        // Small delay to allow user to see success message
        setTimeout(() => {
            this.showInitialPrompt = false;
            this.showProductTypeForm = false;
            this.handleRefresh();
        }, 1500);
    }

    /**
     * Close component silently
     */
    closeComponent() {
        setTimeout(() => {
            this.showInitialPrompt = false;
            this.showProductTypeForm = false;
        }, 2000);
    }

    /**
     * Refresh the page using force:refreshView
     */
    handleRefresh() {
        // Using eval as a workaround for force:refreshView in LWC
        eval("$A.get('e.force:refreshView').fire();");
    }

    /**
     * Show success toast message
     */
    showSuccessMessage(message) {
        const event = new ShowToastEvent({
            title: 'Success',
            message: message,
            variant: 'success',
            mode: 'ponymode'
        });
        this.dispatchEvent(event);
    }

    /**
     * Show info toast message
     */
    showInfoMessage(message) {
        const event = new ShowToastEvent({
            title: 'Info',
            message: message,
            variant: 'info',
            mode: 'ponymode'
        });
        this.dispatchEvent(event);
    }

    /**
     * Show error toast message
     */
    handleError(title, error) {
        console.error(title, error);
        const errorMessage = error.body?.message || error.message || 'An unexpected error occurred';
        
        const event = new ShowToastEvent({
            title: title,
            message: errorMessage,
            variant: 'error',
            mode: 'sticky'
        });
        this.dispatchEvent(event);
    }
}