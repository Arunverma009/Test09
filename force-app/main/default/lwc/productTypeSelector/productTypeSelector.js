// import { LightningElement, api, track } from 'lwc';
// import { ShowToastEvent } from 'lightning/platformShowToastEvent';
// import hasBlankProductType from '@salesforce/apex/ProductTypeHandler.hasBlankProductType';
// import setAllToHardware from '@salesforce/apex/ProductTypeHandler.setAllToHardware';
// import getQuoteLineItems from '@salesforce/apex/ProductTypeHandler.getQuoteLineItems';
// import updateProductTypes from '@salesforce/apex/ProductTypeHandler.updateProductTypes';
// import validateProductTypes from '@salesforce/apex/ProductTypeHandler.validateProductTypes';

// export default class ProductTypeSelector extends LightningElement {
//     @api quoteId;
//     @track showHardwarePopup = false;
//     @track showManualSelectionPopup = false;
//     @track quoteLineItems = [];
//     @track validationMessage = '';
//     @track productTypeOptions = [
//         { label: 'Hardware', value: 'Hardware' },
//         { label: 'Software', value: 'Software' },
//         { label: 'Service', value: 'Service' },
//         { label: 'Subscription', value: 'Subscription' }
//     ];

//     // Public method to be called from parent component
//     @api
//     checkAndShowPopup() {
//         console.log('Checking product types for Quote ID: ' + this.quoteId);
        
//         // First validate to get detailed information
//         validateProductTypes({ quoteId: this.quoteId })
//             .then(validationResult => {
//                 console.log('Validation Result: ' + JSON.stringify(validationResult));
                
//                 if (!validationResult.allHaveProductTypes) {
//                     // Build validation message
//                     this.validationMessage = `${validationResult.missingProductTypes} out of ${validationResult.totalLineItems} line items do not have a Product Type assigned.`;
                    
//                     // Show the Hardware confirmation popup
//                     this.showHardwarePopup = true;
//                 } else {
//                     // All product types are assigned
//                     console.log('All product types are already assigned');
//                     this.showSuccessToast('All product types are already assigned');
//                     this.dispatchCompletionEvent(true);
//                 }
//             })
//             .catch(error => {
//                 console.log('Error validating product types: ' + JSON.stringify(error));
//                 this.showErrorToast('Error checking product types');
//                 this.dispatchCompletionEvent(false);
//             });
//     }

//     handleHardwareYesClick() {
//         console.log('Setting all products to Hardware');
        
//         // Set all products to Hardware
//         setAllToHardware({ quoteId: this.quoteId })
//             .then(() => {
//                 this.showHardwarePopup = false;
//                 this.validationMessage = '';
//                 this.showSuccessToast('All products set to Hardware');
//                 this.dispatchCompletionEvent(true);
//             })
//             .catch(error => {
//                 console.log('Error setting hardware: ' + JSON.stringify(error));
//                 this.showErrorToast('Error updating product types');
//                 this.dispatchCompletionEvent(false);
//             });
//     }

//     handleHardwareNoClick() {
//         console.log('Loading line items for manual selection');
        
//         // Load line items for manual selection
//         getQuoteLineItems({ quoteId: this.quoteId })
//             .then(result => {
//                 console.log('Loaded line items: ' + JSON.stringify(result));
                
//                 // Enhance line items with UI properties
//                 this.quoteLineItems = result.map(item => {
//                     const hasProductType = item.productType && item.productType !== '';
//                     return {
//                         ...item,
//                         rowClass: hasProductType ? '' : 'slds-hint-parent',
//                         comboboxVariant: hasProductType ? 'standard' : 'label-hidden'
//                     };
//                 });
                
//                 this.showHardwarePopup = false;
//                 this.showManualSelectionPopup = true;
//             })
//             .catch(error => {
//                 console.log('Error loading line items: ' + JSON.stringify(error));
//                 this.showErrorToast('Error loading line items');
//                 this.dispatchCompletionEvent(false);
//             });
//     }

//     handleProductTypeChange(event) {
//         const productId = event.target.dataset.productId;
//         const lineItemId = event.target.dataset.lineItemId;
//         const selectedValue = event.detail.value;
        
//         console.log('Product Type changed - LineItemId: ' + lineItemId + ', ProductId: ' + productId + ', Value: ' + selectedValue);
        
//         // Update the local array
//         this.quoteLineItems = this.quoteLineItems.map(item => {
//             if (item.lineItemId === lineItemId) {
//                 const hasProductType = selectedValue && selectedValue !== '';
//                 return { 
//                     ...item, 
//                     productType: selectedValue,
//                     rowClass: hasProductType ? '' : 'slds-hint-parent',
//                     comboboxVariant: hasProductType ? 'standard' : 'label-hidden'
//                 };
//             }
//             return item;
//         });
//     }

//     handleManualSave() {
//         console.log('Validating and saving product types');
        
//         // Validate all items have a product type
//         const itemsWithoutType = this.quoteLineItems.filter(item => !item.productType || item.productType === '');
        
//         if (itemsWithoutType.length > 0) {
//             const productNames = itemsWithoutType.map(item => item.productName).join(', ');
//             this.showErrorToast(`Please select a Product Type for: ${productNames}`);
//             return;
//         }

//         // Prepare update list - matching the Apex ProductTypeUpdate class structure
//         const updates = this.quoteLineItems.map(item => ({
//             productId: item.productId,
//             productType: item.productType
//         }));

//         console.log('Saving product types: ' + JSON.stringify(updates));

//         // Update the products
//         updateProductTypes({ updates: updates })
//             .then(() => {
//                 this.showManualSelectionPopup = false;
//                 this.validationMessage = '';
//                 this.showSuccessToast('Product types updated successfully');
//                 this.dispatchCompletionEvent(true);
//             })
//             .catch(error => {
//                 console.log('Error updating product types: ' + JSON.stringify(error));
//                 this.showErrorToast('Error updating product types');
//                 this.dispatchCompletionEvent(false);
//             });
//     }

//     handleManualCancel() {
//         this.showManualSelectionPopup = false;
//         this.validationMessage = '';
//         this.dispatchCompletionEvent(false);
//     }

//     dispatchCompletionEvent(success) {
//         // Dispatch custom event to parent component
//         const completionEvent = new CustomEvent('producttypecomplete', {
//             detail: { success: success }
//         });
//         this.dispatchEvent(completionEvent);
//     }

//     showSuccessToast(message) {
//         this.dispatchEvent(
//             new ShowToastEvent({
//                 title: 'Success',
//                 message: message,
//                 variant: 'success'
//             })
//         );
//     }

//     showErrorToast(message) {
//         this.dispatchEvent(
//             new ShowToastEvent({
//                 title: 'Error',
//                 message: message,
//                 variant: 'error'
//             })
//         );
//     }
// }