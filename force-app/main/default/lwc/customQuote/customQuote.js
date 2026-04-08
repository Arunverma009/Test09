import { LightningElement, api, track, wire } from 'lwc';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { refreshApex } from '@salesforce/apex';
import { updateRecord } from 'lightning/uiRecordApi';

import getQuoteLines from '@salesforce/apex/QuoteEditor.getQuoteLines';
import bulkUpdateQuoteLines from '@salesforce/apex/QuoteEditor.bulkUpdateQuoteLines';
import bulkDeleteQuoteLines from '@salesforce/apex/QuoteEditor.bulkDeleteQuoteLines';
import searchProducts from '@salesforce/apex/QuoteEditor.searchProducts';
import addProductsToQuote from '@salesforce/apex/QuoteEditor.addProductsToQuote';
import createQuoteLineGroup from '@salesforce/apex/QuoteEditor.createQuoteLineGroup';
import ungroupQuoteLines from '@salesforce/apex/QuoteEditor.ungroupQuoteLines';
import getQuoteGroups from '@salesforce/apex/QuoteEditor.getQuoteGroups';
import moveQuoteLinesToGroup from '@salesforce/apex/QuoteEditor.moveQuoteLinesToGroup';
import updateGroupSummarySubtotals from '@salesforce/apex/QuoteEditor.updateGroupSummarySubtotals';

export default class CustomQuote extends LightningElement {

    @api recordId;

    // =========================
    // DATA
    // =========================
    @track originalQuoteLines = [];
    @track quoteLines = [];
    allQuoteLines = [];

    @track draftValues = [];
    @track selectedRows = [];
    wiredQuoteLinesResult;

    @track isLoading = false;

    // =========================
    // GROUP MODAL
    // =========================
    @track showGroupModal = false;
    @track newGroupName = '';
    @track availableGroups = [];
    @track selectedExistingGroupId = null;

    // =========================
    // ADD PRODUCT MODAL (ENHANCED WITH TABS)
    // =========================
    @track showAddProductModal = false;
    @track productSearchKey = '';
    @track availableProducts = [];
    @track selectedProducts = [];
    @track modalTab = 'SEARCH'; // New: Track active tab in modal
    @track hasProductSearchUI = true; // Flag to check if child component exists

    // =========================
    // COLUMNS
    // =========================
    columns = [
        {
            type: 'button-icon',
            initialWidth: 40,
            typeAttributes: {
                iconName: { fieldName: 'iconName' },
                variant: 'bare',
                name: 'toggle'
            },
            cellAttributes: { class: { fieldName: 'rowClass' } }
        },

        { label: 'Product', fieldName: 'ProductName', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Part Number', fieldName: 'PartNumber', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Description', fieldName: 'Description', editable: true, cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Manufacturer', fieldName: 'Manufacturer', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'List Price', fieldName: 'ListPrice', type: 'currency', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Unit Cost', fieldName: 'UnitCost', type: 'currency', editable: true, cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Unit Price', fieldName: 'UnitPrice', type: 'currency', editable: true, cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Quantity', fieldName: 'Quantity', type: 'number', editable: true, cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'EXT Price', fieldName: 'ExtPrice', type: 'currency', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Margin', fieldName: 'MarginAmount', type: 'currency', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Margin %', fieldName: 'Margin', type: 'number', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: '% Off List Price', fieldName: 'PercentOffList', type: 'number', cellAttributes: { class: { fieldName: 'rowClass' } } },

        { label: 'Subtotal', fieldName: 'Subtotal', type: 'currency', cellAttributes: { class: { fieldName: 'rowClass' } } },

        {
            label: 'Group Subtotal',
            fieldName: 'GroupSubtotal',
            type: 'currency',
            cellAttributes: { class: { fieldName: 'rowClass' } }
        }
    ];

    productColumns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Code', fieldName: 'ProductCode' }
    ];

    // =========================
    // COMPUTED PROPERTIES FOR TABS
    // =========================
    get isSearchTab() {
        return this.modalTab === 'SEARCH';
    }

    get isCreateTab() {
        return this.modalTab === 'CREATE';
    }

    get isAnalyzeTab() {
        return this.modalTab === 'ANALYZE';
    }

    // =========================
    // LOAD DATA
    // =========================
    @wire(getQuoteLines, { quoteId: '$recordId' })
    wiredQuoteLines(result) {

        this.wiredQuoteLinesResult = result;

        if (result.data) {

            this.originalQuoteLines = JSON.parse(JSON.stringify(result.data));

            this.buildGroupedRows(this.originalQuoteLines);

            this.selectedRows = [];

            this.syncGroupTotals();

        } else if (result.error) {

            this.showToast(
                'Error',
                result.error.body?.message || result.error.message,
                'error'
            );
        }
    }

    // =========================
    // BUILD GROUP + CHILD ROWS
    // =========================
    buildGroupedRows(lines) {

        const map = new Map();

        lines.forEach(l => {

            const name = l.QuoteLineGroupName || 'Ungrouped';

            if (!map.has(name)) {
                map.set(name, {
                    rows: [],
                    subtotal: 0
                });
            }

            map.get(name).rows.push(l);
            map.get(name).subtotal += Number(l.Subtotal || 0);
        });

        const rows = [];

        map.forEach((groupData, name) => {

            const groupId = `group-${name}`;

            // GROUP HEADER
            rows.push({
                Id: groupId,
                ProductName: name,
                GroupSubtotal: groupData.subtotal,
                isGroupRow: true,
                expanded: true,
                iconName: 'utility:chevrondown',
                rowClass: 'slds-theme_shade slds-font-weight_bold'
            });

            // CHILD ROWS
            groupData.rows.forEach(l => {
                rows.push({
                    ...l,
                    parentGroupId: groupId,
                    isGroupRow: false,
                    GroupSubtotal: null,
                    rowClass: ''
                });
            });

        });

        this.allQuoteLines = rows;

        this.buildVisibleRows();
    }

    // =========================
    // COLLAPSE / EXPAND
    // =========================
    handleRowAction(event) {

        const { action, row } = event.detail;

        if (action.name === 'toggle' && row.isGroupRow) {

            const grp = this.allQuoteLines.find(r => r.Id === row.Id);

            grp.expanded = !grp.expanded;

            grp.iconName = grp.expanded
                ? 'utility:chevrondown'
                : 'utility:chevronright';

            this.buildVisibleRows();
        }
    }

    buildVisibleRows() {

        const rows = [];

        this.allQuoteLines.forEach(r => {

            if (r.isGroupRow) {

                rows.push({ ...r });

                if (r.expanded) {

                    rows.push(
                        ...this.allQuoteLines
                            .filter(
                                c =>
                                    !c.isGroupRow &&
                                    c.parentGroupId === r.Id
                            )
                            .map(c => ({ ...c }))
                    );
                }
            }
        });

        this.quoteLines = rows;
    }

    // =========================
    // SELECTION
    // =========================
    handleRowSelection(event) {

        this.selectedRows = event.detail.selectedRows.filter(
            r => !r.isGroupRow
        );
    }

    // =========================
    // PRODUCT MODAL WITH TABS (ENHANCED)
    // =========================
    handleAddAssets() {
        this.showAddProductModal = true;
        this.modalTab = 'SEARCH'; // Always default to SEARCH tab when opening
    }

    closeProductModal() {
        this.showAddProductModal = false;
        this.availableProducts = [];
        this.selectedProducts = [];
        this.modalTab = 'SEARCH'; // Reset to default tab
    }

    // NEW: Handle tab changes in the modal
    handleModalTabChange(event) {
        this.modalTab = event.detail;
    }

    handleProductSearch(e) {

        this.productSearchKey = e.target.value;

        if (!this.productSearchKey) return;

        searchProducts({
            quoteId: this.recordId,
            searchKey: this.productSearchKey
        })
            .then(res => this.availableProducts = res)
            .catch(err =>
                this.showToast(
                    'Error',
                    err.body?.message || err.message,
                    'error'
                )
            );
    }

    handleProductRowSelect(e) {
        this.selectedProducts = e.detail.selectedRows;
    }

    async handleAddSelectedProducts() {

        this.isLoading = true;

        try {

            const count = await addProductsToQuote({
                quoteId: this.recordId,
                productIds: this.selectedProducts.map(p => p.Id)
            });

            this.closeProductModal();
            await refreshApex(this.wiredQuoteLinesResult);

            this.showToast('Success', `${count} products added`, 'success');

        } catch (e) {

            this.showToast('Error', e.body?.message || e.message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    // =========================
    // GROUP MODAL
    // =========================
    async handleOpenGroupModal() {

        if (!this.selectedRows.length)
            return this.showToast('Info', 'Select quote lines first', 'info');

        this.showGroupModal = true;

        const groups = await getQuoteGroups({ quoteId: this.recordId });

        this.availableGroups = groups.map(g => ({
            label: g.Name,
            value: g.Id
        }));
    }

    handleExistingGroupChange(e) {
        this.selectedExistingGroupId = e.detail.value;
    }

    handleGroupNameChange(e) {
        this.newGroupName = e.target.value;
    }

    closeGroupModal() {
        this.showGroupModal = false;
        this.newGroupName = '';
        this.selectedExistingGroupId = null;
    }

    async handleMoveToGroup() {

        if (!this.selectedExistingGroupId)
            return this.showToast('Info', 'Choose group', 'info');

        this.isLoading = true;

        try {

            await moveQuoteLinesToGroup({
                groupId: this.selectedExistingGroupId,
                quoteLineIds: this.selectedRows.map(r => r.Id)
            });

            await refreshApex(this.wiredQuoteLinesResult);
            this.closeGroupModal();
            this.showToast('Success', 'Moved to group', 'success');

        } catch (e) {

            this.showToast('Error', e.body?.message || e.message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    async createCustomGroup() {

        if (!this.newGroupName.trim()) return;

        this.isLoading = true;

        try {

            await createQuoteLineGroup({
                quoteId: this.recordId,
                groupName: this.newGroupName,
                quoteLineIds: this.selectedRows.map(r => r.Id)
            });

            await refreshApex(this.wiredQuoteLinesResult);
            this.closeGroupModal();

            this.showToast('Success', 'Group created', 'success');

        } catch (e) {

            this.showToast('Error', e.body?.message || e.message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    // =========================
    // UNGROUP
    // =========================
    async handleUngroup() {

        this.isLoading = true;

        try {

            await ungroupQuoteLines({
                quoteLineIds: this.selectedRows.map(r => r.Id)
            });

            await refreshApex(this.wiredQuoteLinesResult);

            this.showToast('Success', 'Ungrouped', 'success');

        } catch (e) {

            this.showToast('Error', e.body?.message || e.message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    // =========================
    // REPRICE
    // =========================
    handleRepriceAll() {

        this.isLoading = true;

        updateRecord({
            fields: { Id: this.recordId, IsSyncing: true }
        })
            .then(() => refreshApex(this.wiredQuoteLinesResult))
            .finally(() => {
                this.isLoading = false;
                this.showToast('Success', 'Repriced', 'success');
            });
    }

    // =========================
    // DELETE
    // =========================
    async handleBulkDelete() {

        this.isLoading = true;

        try {

            await bulkDeleteQuoteLines({
                quoteLineIds: this.selectedRows.map(r => r.Id)
            });

            await refreshApex(this.wiredQuoteLinesResult);

            this.showToast('Success', 'Deleted', 'success');

        } catch (e) {

            this.showToast('Error', e.body?.message || e.message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    // =========================
    // SAVE
    // =========================
    async handleSave(event) {

        this.isLoading = true;

        try {

            await bulkUpdateQuoteLines({
                draftValuesJson: JSON.stringify(event.detail.draftValues)
            });

            this.draftValues = [];

            await refreshApex(this.wiredQuoteLinesResult);

            this.showToast('Success', 'Updated', 'success');

        } catch (e) {

            this.showToast('Error', e.body?.message || e.message, 'error');

        } finally {
            this.isLoading = false;
        }
    }

    // =========================
    // SYNC GROUP TOTALS
    // =========================
    async syncGroupTotals() {

        try {

            await updateGroupSummarySubtotals({
                quoteId: this.recordId
            });

        } catch (e) {

            console.error('Failed updating group totals', e);

        }
    }

    // =========================
    // TOAST
    // =========================
    showToast(title, message, variant) {
        this.dispatchEvent(new ShowToastEvent({ title, message, variant }));
    }
}