import { LightningElement, track, wire, api } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { getRecord, getFieldValue, updateRecord } from 'lightning/uiRecordApi';
import hasBlankProductType from '@salesforce/apex/QuoteProductTypeService.hasBlankProductType';
import setAllToHardware from '@salesforce/apex/QuoteProductTypeService.setAllToHardware';
import getProductsForManualUpdate from '@salesforce/apex/QuoteProductTypeService.getProductsForManualUpdate';
import updateProductTypes from '@salesforce/apex/QuoteProductTypeService.updateProductTypes';
import getProductTypePicklist from '@salesforce/apex/QuoteProductTypeService.getProductTypePicklist';
import validateStatusChange from '@salesforce/apex/QuoteProductTypeService.validateStatusChange';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import STATUS_FIELD from '@salesforce/schema/Quote.Status';
 
const FIELDS = [STATUS_FIELD];
 
export default class QuoteProductTypePopup extends LightningElement {
 
    @track showPopup = false;
    @track showManualScreen = false;
    @track products = [];
    @track productTypeOptions = [];
    @track isLoading = false;
    @track pendingStatusChange = null;
 
    recordId;
    previousStatus;
    statusChangeAttempt = false;
    lastStatusCheckTime = 0;
    autoReopenPopup = false;
    pendingStatusOnError = null;
    observerInstance = null;
 
    @wire(CurrentPageReference)
    getStateParameters(pageRef) {
        if (pageRef) {
            this.recordId = pageRef.attributes.recordId;
            if (this.recordId) {
                this.initializeComponent();
                this.setupStatusChangeInterception();
                // Start watching for error close button
                this.watchForErrorCloseButton();
            }
        }
    }
 
    @wire(getRecord, { recordId: '$recordId', fields: FIELDS })
    wiredQuote({ error, data }) {
        if (data) {
            const currentStatus = getFieldValue(data, STATUS_FIELD);
           
            if (this.previousStatus && this.previousStatus !== currentStatus) {
                console.log('Quote status changed from', this.previousStatus, 'to', currentStatus);
                
                const now = new Date().getTime();
                if (now - this.lastStatusCheckTime > 2000) {
                    this.previousStatus = currentStatus;
                }
            }
           
            this.previousStatus = currentStatus;
        } else if (error) {
            console.error('Error loading quote:', error);
        }
    }
 
    initializeComponent() {
        this.checkForBlank();
        this.loadPicklistValues();
    }

    setupStatusChangeInterception() {
        setTimeout(() => {
            this.monitorStatusField();
            this.setupFormInterception();
        }, 1000);
    }

    watchForErrorCloseButton() {
        console.log('Starting error toast observer...');

        this.observerInstance = new MutationObserver((mutations) => {
            // Check for toast messages
            const toasts = document.querySelectorAll(
                '.forceToastMessage, .slds-notify_toast, [role="alert"]'
            );

            toasts.forEach(toast => {
                // Check if this is an error toast
                const isError = toast.classList.contains('forceToastMessage--error') || 
                               toast.classList.contains('slds-theme_error') ||
                               toast.querySelector('.slds-icon-utility-error');

                if (!isError) return;

                const text = toast.innerText || toast.textContent || '';

                // Check for your specific trigger error messages
                if (
                    text.includes('Cannot change quote status') ||
                    (text.includes('Product Type') && text.includes('assign'))
                ) {
                    console.log('Product Type error toast detected');

                    // Find the close button
                    const closeBtn = toast.querySelector(
                        'button.slds-notify__close, ' +
                        'button[title="Close"], ' +
                        'button.toastClose, ' +
                        'lightning-button-icon[alternative-text="Close"]'
                    );

                    if (closeBtn && !closeBtn.dataset.popupWatched) {
                        // Mark as watched to avoid duplicate listeners
                        closeBtn.dataset.popupWatched = 'true';

                        console.log('Error toast close button found and wired');

                        closeBtn.addEventListener('click', () => {
                            console.log('Error toast close button clicked - opening popup');

                            // Small delay to ensure toast is fully dismissed
                            setTimeout(() => {
                                this.showPopup = true;
                                this.showManualScreen = false;
                                this.isLoading = false;

                                this.showToast(
                                    'Action Required',
                                    'Please assign Product Types to proceed with status change',
                                    'warning'
                                );
                            }, 100);
                        }, { once: true }); // Use once: true to auto-remove listener after first click
                    }
                }
            });
        });

        // Observe the entire document for toast additions
        this.observerInstance.observe(document.body, {
            childList: true,
            subtree: true,
            attributes: false
        });

        console.log('Error toast observer active');
    }


    // Helper method to load current status if needed
    loadCurrentStatus() {
        const statusField = document.querySelector(
            '[data-field-id="Status"], [name="Status"]'
        );
        if (statusField && statusField.value) {
            this.previousStatus = statusField.value;
        }
    }

    monitorStatusField() {
        const statusElements = document.querySelectorAll(
            '[data-field-id="Status"], [name="Status"], input[title="Status"]'
        );
        
        console.log('Found status elements:', statusElements.length);
        
        statusElements.forEach(element => {
            const originalValue = element.value;
            
            element.addEventListener('change', (e) => {
                console.log('Status field changed from', originalValue, 'to', e.target.value);
                
                if (e.target.value && e.target.value !== this.previousStatus) {
                    e.preventDefault();
                    e.stopPropagation();
                    
                    this.lastStatusCheckTime = new Date().getTime();
                    this.handleStatusChangeAttempt(e.target.value, originalValue);
                }
            }, true);
            
            element.addEventListener('blur', (e) => {
                if (e.target.value && e.target.value !== this.previousStatus) {
                    console.log('Status blur detected');
                    this.handleStatusChangeAttempt(e.target.value, this.previousStatus);
                }
            }, true);
        });
    }

    setupFormInterception() {
        const saveButtons = document.querySelectorAll(
            'button[name="save"], button[title="Save"], [aria-label="Save"], button.slds-button_brand'
        );
        
        console.log('Found save buttons:', saveButtons.length);
        
        saveButtons.forEach(button => {
            button.addEventListener('click', (e) => {
                const statusField = document.querySelector(
                    '[data-field-id="Status"], [name="Status"]'
                );
                
                if (statusField && statusField.value !== this.previousStatus) {
                    console.log('Save clicked with status change pending');
                    e.preventDefault();
                    e.stopPropagation();
                    
                    this.handleStatusChangeAttempt(statusField.value, this.previousStatus);
                }
            }, true);
        });
    }

    handleStatusChangeAttempt(newStatus, oldStatus) {
        console.log('Status change attempt - From:', oldStatus, 'To:', newStatus);
        
        this.isLoading = true;
        this.statusChangeAttempt = true;
        this.pendingStatusChange = newStatus;
        this.autoReopenPopup = true;
        
        validateStatusChange({ 
            quoteId: this.recordId, 
            newStatus: newStatus 
        })
            .then(result => {
                console.log('Validation result:', result);
                
                if (result.canChange) {
                    console.log('Status change allowed - proceeding');
                    this.isLoading = false;
                    this.statusChangeAttempt = false;
                    this.autoReopenPopup = false;
                    
                    this.applyStatusUpdate(newStatus);
                } else if (result.hasBlankProducts) {
                    console.log('Status change blocked - showing product type popup');
                    this.isLoading = false;
                    this.showPopup = true;
                    this.showToast('Warning', 'Please assign Product Types before changing status', 'warning');
                }
            })
            .catch(error => {
                this.isLoading = false;
                this.statusChangeAttempt = false;
                console.error('Error validating status change:', error);
                this.showToast('Error', 'Failed to validate status change', 'error');
                
                if (this.previousStatus) {
                    this.resetStatusField(this.previousStatus);
                }
            });
    }

    resetStatusField(previousValue) {
        const statusField = document.querySelector(
            '[data-field-id="Status"], [name="Status"]'
        );
        
        if (statusField) {
            statusField.value = previousValue;
            console.log('Status field reset to:', previousValue);
        }
    }

    applyStatusUpdate(newStatus) {
        const fields = {
            Id: this.recordId,
            Status: newStatus
        };

        updateRecord({ fields })
            .then(() => {
                console.log('Status updated to:', newStatus);
                this.showToast('Success', `Status changed to ${newStatus}`, 'success');
                this.pendingStatusChange = null;
                this.pendingStatusOnError = null;
                this.autoReopenPopup = false;
                
                setTimeout(() => {
                    this.refreshView();
                }, 500);
            })
            .catch(error => {
                console.error('Error updating status:', error);
                const errorMessage = error.body?.message || error.message || 'Unknown error';
                
                console.log('Error message:', errorMessage);
                
                if (errorMessage.includes('Cannot change quote status') || 
                    errorMessage.includes('Product Type') ||
                    errorMessage.includes('Assign Product Types')) {
                    
                    console.log('Trigger blocked status change - storing pending status');
                    this.pendingStatusOnError = newStatus;
                    this.pendingStatusChange = newStatus;
                    
                    // Reset the field but don't close popup yet
                    this.resetStatusField(this.previousStatus);
                    
                    // The error toast will appear, and our observer will handle the close button
                } else {
                    this.showToast('Error', 'Failed to update status: ' + errorMessage, 'error');
                    this.resetStatusField(this.previousStatus);
                    this.autoReopenPopup = false;
                    this.pendingStatusChange = null;
                }
            });
    }
 
    checkForBlank() {
        hasBlankProductType({ quoteId: this.recordId })
            .then(result => {
                this.showPopup = result;
                console.log('Has blank products:', result);
            })
            .catch(error => {
                console.error('Error checking blank products:', error);
                this.showToast('Error', 'Failed to check product types', 'error');
            });
    }
 
    loadPicklistValues() {
        getProductTypePicklist()
            .then(data => {
                this.productTypeOptions = data.map(val => {
                    return { label: val, value: val };
                });
                console.log('Loaded picklist options:', this.productTypeOptions);
            })
            .catch(error => {
                console.error('Error loading picklist:', error);
                this.showToast('Error', 'Failed to load product type options', 'error');
            });
    }
 
    handleYes() {
        this.isLoading = true;
        this.autoReopenPopup = false;
        
        setAllToHardware({ quoteId: this.recordId })
            .then(() => {
                this.showPopup = false;
                this.showManualScreen = false;
                this.showToast('Success', 'All products set to Hardware', 'success');
                
                if (this.pendingStatusChange || this.pendingStatusOnError) {
                    const statusToApply = this.pendingStatusChange || this.pendingStatusOnError;
                    console.log('Applying pending status change:', statusToApply);
                    setTimeout(() => {
                        this.applyStatusUpdate(statusToApply);
                    }, 500);
                } else {
                    this.isLoading = false;
                    this.refreshView();
                }
            })
            .catch(error => {
                this.isLoading = false;
                console.error('Error setting to hardware:', error);
                this.showToast('Error', 'Failed to update products', 'error');
            });
    }
 
    handleNo() {
        this.isLoading = true;
        this.autoReopenPopup = false;
        
        getProductsForManualUpdate({ quoteId: this.recordId })
            .then(data => {
                this.products = data.map(p => ({
                    productId: p.productId,
                    productName: p.productName,
                    productType: p.productType || ''
                }));
                console.log('Loaded products for manual update:', this.products);
                this.showManualScreen = true;
                this.isLoading = false;
            })
            .catch(error => {
                this.isLoading = false;
                console.error('Error loading products:', error);
                this.showToast('Error', 'Failed to load products', 'error');
            });
    }
 
    handleTypeChange(event) {
        const productId = event.target.dataset.id;
        const value = event.detail.value;
 
        console.log('Type changed for product:', productId, 'to:', value);
 
        this.products = this.products.map(p => {
            if (p.productId === productId) {
                return { ...p, productType: value };
            }
            return p;
        });
 
        console.log('Updated products array:', this.products);
    }
 
    handleSave() {
        const missing = this.products.some(p => !p.productType);
 
        if (missing) {
            this.showToast('Error', 'Please select Product Type for all products', 'error');
            return;
        }
 
        this.isLoading = true;
        this.autoReopenPopup = false;
 
        const productsToSave = this.products.map(p => ({
            productId: p.productId,
            productName: p.productName,
            productType: p.productType
        }));
 
        console.log('Saving products:', productsToSave);
 
        updateProductTypes({ products: productsToSave })
            .then(() => {
                console.log('Products updated successfully');
                this.showToast('Success', 'Product Types updated successfully', 'success');
                this.showPopup = false;
                this.showManualScreen = false;
                this.isLoading = false;
               
                if (this.pendingStatusChange || this.pendingStatusOnError) {
                    const statusToApply = this.pendingStatusChange || this.pendingStatusOnError;
                    console.log('Applying pending status change after manual update:', statusToApply);
                    setTimeout(() => {
                        this.applyStatusUpdate(statusToApply);
                    }, 500);
                } else {
                    this.refreshView();
                }
            })
            .catch(error => {
                this.isLoading = false;
                const message = error.body?.message || error.message || 'Unknown error occurred';
                console.error('Error saving products:', error);
                console.error('Error details:', JSON.stringify(error));
                this.showToast('Error', 'Failed to save: ' + message, 'error');
            });
    }
 
    handleCancel() {
        console.log('User cancelled manual screen');
        
        this.showManualScreen = false;
        this.products = [];
        
        if (this.pendingStatusChange || this.pendingStatusOnError) {
            this.showPopup = true;
        }
    }
 
    handleClose() {
        console.log('User closed popup - pendingStatusChange:', this.pendingStatusChange);
        
        this.showManualScreen = false;
        this.products = [];
        this.isLoading = false;
        
        if (this.pendingStatusChange || this.pendingStatusOnError) {
            console.log('Keeping popup open - pending status change exists');
            this.showPopup = true;
            this.showToast('Warning', 'Please complete product types to change status', 'warning');
        } else {
            this.showPopup = false;
            this.resetStatusField(this.previousStatus);
        }
    }
 
    refreshView() {
        try {
            eval("$A.get('e.force:refreshView').fire();");
        } catch(e) {
            console.log('Lightning refresh not available');
        }
       
        setTimeout(() => {
            window.location.reload();
        }, 1000);
    }
 
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({
            title,
            message,
            variant,
            mode: 'dismissable'
        }));
    }

    disconnectedCallback() {
        if (this.observerInstance) {
            this.observerInstance.disconnect();
            console.log('Error toast observer disconnected');
        }
    }
}