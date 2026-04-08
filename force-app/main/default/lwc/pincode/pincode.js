import { LightningElement, track } from 'lwc';
import getLocationFromPincode from '@salesforce/apex/PostalCode.getLocationFromPinCode';
import getDetailsByPostOfficeName from '@salesforce/apex/PostalCode.getDetailsByPostOfficeName';

export default class PincodeLookup extends LightningElement {
    @track pincode = '';
    @track postOfficeName = '';
    @track locationData = [];
    @track error;
    @track isLoading = false;
    @track activeTab = 'pincode';
    @track filterData =[];
    page= 1;
    pageSize = 10;



    handlePincodeChange(event) {
        this.pincode = event.target.value;
        this.clearState();
    }

    handlePostOfficeChange(event) {
        this.postOfficeName = event.target.value;
        this.clearState();
    }

    handleTabChange(event) {
        // const newTab = event.target.value;
        // console.log('@@'+newTab);
        // if (newTab && newTab !== this.activeTab) {
        //     this.activeTab = newTab;
        // }
            this.clearAllData();
    }

    handleClick(event) {
        if (event.keyCode === 13) {
            if (this.activeTab === 'pincode') {
                this.searchPincode();
            } else {
                this.searchPostOffice();
            }
        }
    }

    searchPincode() {
        if (!this.pincode || this.pincode.trim().length !== 6) {
            this.error = 'Please enter a valid 6-digit pincode';
            return;
        }

        this.clearState(true);
        getLocationFromPincode({ pincode: this.pincode.trim() })
            .then(result => this.handleResult(result))
            .catch(error => this.handleError(error))
            .finally(() => this.isLoading = false);
    }

    searchPostOffice() {
        if (!this.postOfficeName || this.postOfficeName.trim().length < 3) {
            this.error = 'Please enter a valid post office name';
            return;
        }

        this.clearState(true);
        getDetailsByPostOfficeName({ postOfficeName: this.postOfficeName.trim() })
            .then(result => this.handleResult(result))
            .catch(error => this.handleError(error))
            .finally(() => this.isLoading = false);
    }

    handleResult(result) {
        if (result && result.Status === 'Success' && result.PostOffice && result.PostOffice.length > 0) {
            this.locationData = result.PostOffice;
            this.page = 1;
            this.updatePagination();
           
        } else {
            this.error = result.Message || 'No data found.';
        }
    }

    handleError(error) {
        console.error('API Error:', error);
        this.error = error.body ? error.body.message : 'Error fetching data. Please try again.';
    }

    clearState(isLoading = false) {
        this.error = null;
        this.locationData = [];
        this.filteredData = [];
        this.isLoading = isLoading;
        this.page = 1;
    }
    clearAllData() {
        this.pincode = '';
        this.postOfficeName = '';
        this.error = null;
        this.locationData = [];
        this.isLoading = false;
    }

    updatePagination(){
         const start = (this.page - 1) * this.pageSize;
         const end = this.page * this.pageSize;
         this.filteredData = this.locationData.slice(start, end);
    }

    handleNext() {
    if (this.page < this.totalPages) {
        this.page++;
        this.updatePagination();
       }
    }

    handlePrev() {
    if (this.page > 1) {
        this.page--;
        this.updatePagination();
      }
    }
     get isPincodeTab() {
        return this.activeTab === 'pincode';
    }

    get isPostOfficeTab() {
        return this.activeTab === 'postoffice';
    }

    get totalPages(){
        return Math.ceil(this.locationData.length / this.pageSize);
    }
    get isPreviousDisabled() {
        return this.page <= 1;
    }
    get isNextDisabled() {
        return this.page >= this.totalpages;
    }

}