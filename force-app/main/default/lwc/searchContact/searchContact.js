import { LightningElement, wire } from 'lwc';
import findContacts from '@salesforce/apex/SearchContacts.findContacts';
export default class SearchContact extends LightningElement {
    searchKey;
    condata;
    error;
    handleChange(event)
    {
        this.searchKey= event.target.value;
        console.log('this.searchKey',this.searchKey);
    }
    /*****Wire a Property ******/
    // @wire(findContacts,{searchtext:'$searchKey'}) contact;
    /****Wire a function ******/
    @wire(findContacts,{searchtext:'$searchKey'}) conatctf({error,data}){
        if(data)
        {
          this.condata=data;
        }
        else
        {
           this.error=error;
           this.condata=undefined;

        }
    };
}