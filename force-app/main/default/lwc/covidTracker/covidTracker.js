import { LightningElement, track } from 'lwc';
import getCovidSummary from '@salesforce/apex/CovidAPIService.getCovidSummary';

export default class CovidTracker extends LightningElement {
  @track dataList;
  @track error;
  @track isLoading = false;
  
  column = [
    { label: 'Date', fieldName: 'formattedDate' },
    { label: 'Positive Cases', fieldName: 'positive', type: 'number' },
    { label: 'Negative Cases', fieldName: 'negative', type: 'number' },
    { label: 'Pending Cases', fieldName: 'pending', type: 'number' },
    { label: 'Total Tests', fieldName: 'totalTestResults', type: 'number' },
    { label: 'Hospitalized Currently', fieldName: 'hospitalizedCurrently', type: 'number' },
    { label: 'In ICU', fieldName: 'inIcuCurrently', type: 'number' },
    { label: 'On Ventilator', fieldName: 'onVentilatorCurrently', type: 'number' },
    { label: 'Hospitalized', fieldName: 'hospitalized', type: 'number' },
    { label: 'Total Deaths', fieldName: 'death', type: 'number' }
  ];


  handleFetchData() {
    this.isLoading = true;
    this.error = null;
    this.dataList = null;
    
    getCovidSummary()
      .then(result => {
        const parsedData = JSON.parse(result);
        
        this.dataList = parsedData.slice(0, 10).map(row => {
          return {
            ...row,
            formattedDate: this.formatDate(row.date)
          };
        });
      })
      .catch(error => {
        this.error = error.body?.message || error.message || 'An error occurred while fetching COVID data';
        this.dataList = null;
      })
      .finally(() => {
        this.isLoading = false;
      });
  }

  formatDate(rawDate) {
    if (!rawDate) return '';
    const dateStr = rawDate.toString();
    return `${dateStr.substring(4, 6)}/${dateStr.substring(6)}/${dateStr.substring(0, 4)}`;
  }
}