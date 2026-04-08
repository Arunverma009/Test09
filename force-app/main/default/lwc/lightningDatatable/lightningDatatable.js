import { LightningElement, wire } from 'lwc';
import getContact from '@salesforce/apex/getContactList.getContact';
//Always Declare columns before the export
const column=[
    {label:'FirstName',fieldName:'FirstName',type:'text'},
    {label:'LastName', fieldName:'LastName',type:'text'},
    {label:'Phone',fieldName:'Phone',type:'phone'},
    {label:'Email',fieldName:'Email',type:'email'}
];

export default class LightningDatatable extends LightningElement {
    col= column;
    @wire(getContact)contacts;

}